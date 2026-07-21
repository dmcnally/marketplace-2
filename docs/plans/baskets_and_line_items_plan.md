# Baskets and Line Items Plan

## Goal

Add baskets that hold a customer's current purchase intent while preserving the exact product and variant revisions that the customer last accepted.

A basket is operational, mutable state and is not a recordable. Product and variant recordings provide stable catalog identities, while their immutable recordables provide revision snapshots.

This design should make it straightforward to:

- show the product and price originally added to the basket
- detect product or variant changes made after an item was added
- distinguish a changed item from an unavailable item
- require the customer to acknowledge current catalog data before checkout
- avoid copying catalog pricing data into basket lines

Order items are a separate model created at checkout. They are outside this plan.

## Initial Assumptions

- Version 1 supports authenticated customers and associates each basket with a `Person`.
- Each basket belongs to the same `Bucket` as its catalog recordings.
- There is at most one active basket for a person in a bucket.
- Quantities are positive whole numbers.
- The marketplace operates in GBP. `Variant#price_in_minor_currency` is interpreted as pence.
- The GBP assumption should live in one application-level constant or configuration value rather than being repeated through models and views.
- Guest basket ownership, inventory allocation, promotions, tax, shipping, and order persistence are follow-up work.

## Core Decisions

1. Keep baskets outside the Recording/Recordable hierarchy.
   A basket changes frequently as quantities and selections change. It is operational workflow state, not immutable catalog content.

2. Give each line stable identity references and immutable revision references.
   A line item references the product and variant `Recording` rows as stable identities. It also references the exact `Product` and `Variant` recordable rows accepted when the item was added or refreshed.

3. Do not store catalog prices on basket lines.
   The accepted variant revision is immutable and contains `price_in_minor_currency`, so the basket can derive its accepted unit price from that revision.

4. Treat order items as a separate checkout result.
   An order item must persist the actual commercial terms applied at checkout, including currency and final monetary amounts. It must not rely only on the basket line or live catalog.

5. Never refresh a stale line silently.
   Reading or displaying a basket must not replace its accepted revisions. The customer should explicitly accept the current revisions before checkout proceeds.

6. Use stable variant identity to merge basket additions.
   An active basket has at most one line for a given `variant_recording`. Adding the same variant again increments that line's quantity. If the existing line is stale, the add operation should refresh both accepted revisions to the current revisions as part of the customer's new selection.

## Conceptual Model

```text
Basket
  belongs to Bucket
  belongs to Person
  has many LineItems

LineItem
  belongs to Basket
  belongs to product_recording  -> Recording (stable product identity)
  belongs to variant_recording  -> Recording (stable variant identity)
  belongs to product_revision   -> Product   (accepted immutable snapshot)
  belongs to variant_revision   -> Variant   (accepted immutable snapshot and price)
```

The association names `product_revision` and `variant_revision` are intentional. Calling them simply `product` and `variant` would hide the distinction between current catalog state and the revision accepted by the customer.

## Proposed Schema

### `baskets`

Columns:

- `bucket_id`, required foreign key
- `person_id`, required foreign key
- `status`, required string, default `active`
- `checked_out_at`, optional datetime
- timestamps

Initial statuses:

- `active`
- `checked_out`
- `abandoned`

Indexes and constraints:

- index on `[bucket_id, person_id]`
- partial unique index on `[bucket_id, person_id]` where `status = 'active'`
- check constraint limiting `status` to the supported values
- check constraint requiring `checked_out_at` when status is `checked_out`

Use `dependent: :destroy` for line items while a basket remains an operational object. Once checkout and orders exist, checkout should preserve the order independently before the basket is removed or retained for history.

### `line_items`

Columns:

- `basket_id`, required foreign key
- `product_recording_id`, required foreign key to `recordings`
- `variant_recording_id`, required foreign key to `recordings`
- `product_revision_id`, required foreign key to `products`
- `variant_revision_id`, required foreign key to `variants`
- `quantity`, required integer, default `1`
- timestamps

Indexes and constraints:

- unique index on `[basket_id, variant_recording_id]`
- index on `product_recording_id`
- index on `product_revision_id`
- index on `variant_revision_id`
- check constraint requiring `quantity > 0`
- foreign keys should use restrictive deletion behavior so referenced recordings and revisions cannot disappear while a basket line uses them

No price or currency column belongs on `line_items` in version 1.

## Model Associations

The initial model shape should be close to:

```ruby
class Basket < ApplicationRecord
  belongs_to :bucket
  belongs_to :person

  has_many :line_items, dependent: :destroy
end
```

```ruby
class LineItem < ApplicationRecord
  belongs_to :basket

  belongs_to :product_recording, class_name: "Recording"
  belongs_to :variant_recording, class_name: "Recording"

  belongs_to :product_revision, class_name: "Product"
  belongs_to :variant_revision, class_name: "Variant"
end
```

Add inverse basket/person/bucket associations where they improve normal query paths. Do not add basket concerns to `Recording` or add `Basket`/`LineItem` to `Recording::RECORDABLE_TYPES`.

## Line Item Invariants

Validate these relationships whenever a line is added or refreshed:

- `product_recording.recordable_type` is `Product`
- `variant_recording.recordable_type` is `Variant`
- `variant_recording.parent_id == product_recording.id`
- both recordings belong to the basket's bucket
- both recordings are kept rather than discarded
- `product_revision_id == product_recording.recordable_id`
- `variant_revision_id == variant_recording.recordable_id`

The last two checks are creation/refresh checks, not permanent validity checks. A later catalog edit is expected to make those IDs differ; that difference is how the basket detects staleness.

Rails validations should provide useful errors, but creation and refresh should happen through one domain operation so callers cannot accidentally assemble inconsistent references. Database foreign keys and check constraints should enforce the portions of the contract that PostgreSQL can express directly.

## Stale and Unavailable Detection

A line can derive its state without a stored status column.

```ruby
def product_changed?
  product_recording.recordable_id != product_revision_id
end

def variant_changed?
  variant_recording.recordable_id != variant_revision_id
end

def stale?
  product_changed? || variant_changed?
end

def unavailable?
  product_recording.discarded? ||
    variant_recording.discarded? ||
    variant_recording.parent_id != product_recording_id
end
```

Useful derived comparisons include:

- accepted product revision versus current product revision
- accepted variant revision versus current variant revision
- accepted price versus current price
- whether either stable recording has been discarded
- whether the variant still belongs to the same product recording

Price change detection is explicit:

```ruby
variant_revision.price_in_minor_currency !=
  variant_recording.recordable.price_in_minor_currency
```

Version 1 should treat any product or variant revision change as stale and require acknowledgement. A later version can classify changes and allow non-material changes to pass automatically, but that policy should not be embedded prematurely.

Do not persist `stale` or `price_changed` flags. They are projections of the four references and current recording state and could themselves become stale.

## Basket Pricing

The basket's accepted unit price comes from:

```ruby
line_item.variant_revision.price_in_minor_currency
```

The accepted line total is:

```ruby
line_item.quantity * line_item.variant_revision.price_in_minor_currency
```

The basket can also calculate a current preview from `variant_recording.recordable`, but the UI and calling code must distinguish accepted totals from current totals when a line is stale.

All version 1 amounts are pence and use a centralized `GBP` currency setting. Currency should still be stored explicitly on future order items because an order is a durable financial fact.

## Domain Operations

Keep multi-record behavior out of controllers. Introduce small command/service objects following the naming conventions chosen during implementation.

### Find or Create Active Basket

Inputs:

- bucket
- person

Behavior:

- return the person's existing active basket for the bucket
- otherwise create one
- handle the partial unique index safely if concurrent requests race

### Add Item

Inputs:

- basket
- variant recording
- quantity

Behavior:

1. Verify the basket is active.
2. Verify the recording is a kept variant recording.
3. Resolve its parent product recording.
4. Verify the product recording is kept and in the basket's bucket.
5. Capture both recordings' current recordables as the accepted revisions.
6. Create the line or increment the existing line for that variant recording.
7. When incrementing an existing stale line, refresh both revision references in the same transaction.

### Change Quantity

Inputs:

- line item
- quantity

Behavior:

- require an active basket
- update to a positive quantity
- use item removal rather than quantity zero
- do not refresh accepted revisions as a side effect

### Refresh Item

Inputs:

- line item

Behavior:

1. Lock the line and its product and variant recordings.
2. reject refresh if either recording is discarded or their parent relationship no longer matches
3. replace both revision references with the recordings' current recordables
4. preserve quantity

Refreshing both revisions together avoids accepting a product revision and variant revision observed at different moments.

### Remove Item

Delete the line from an active basket. Basket line removal is not catalog deletion and does not need the Recording discard lifecycle.

## Concurrency

Catalog state can change between a stale check and a write. Add and refresh operations should run in a transaction and lock the product and variant recordings in a deterministic order before capturing their recordable IDs.

The future checkout operation must also:

1. lock the basket and its lines
2. lock all referenced product and variant recordings in deterministic order
3. verify the basket is active
4. verify every recording is kept and every parent relationship still matches
5. compare every accepted revision ID with the locked recording's current recordable ID
6. stop checkout if any line is stale or unavailable
7. calculate final commercial terms
8. create the order and order items
9. mark the basket checked out

Those steps must occur in one database transaction. A check performed before that transaction is useful for display but is not sufficient for checkout correctness.

## Order Boundary

Basket lines and order items should not share a table or lifecycle.

A basket line is mutable intent and may derive its accepted catalog price from an immutable variant revision. An order item is an immutable statement of what was sold and should eventually persist at least:

- product and variant recording references for traceability
- product and variant revision references for provenance
- display names or descriptions as sold
- quantity
- unit price in minor units
- currency (`GBP` initially)
- applied discounts, taxes, and final totals as required by the pricing design

The immutable catalog revisions do not replace order pricing fields because catalog data cannot explain promotions, taxes, rounding, or other terms applied during checkout.

## Query and Presentation Guidance

Load basket lines with all four references to avoid repeated polymorphic queries:

```ruby
basket.line_items.includes(
  :product_revision,
  :variant_revision,
  product_recording: :recordable,
  variant_recording: :recordable
)
```

Presentation should distinguish these cases:

- unchanged: show the accepted revision and accepted price
- changed: show what changed and require refresh/acceptance
- price changed: show accepted and current prices explicitly
- unavailable: prevent refresh and checkout, and offer removal

Do not update a line merely because the basket page was rendered.

## Implementation Steps

1. Add a centralized version 1 marketplace currency setting with value `GBP`.
2. Create the `baskets` migration with ownership, lifecycle state, constraints, and the partial unique active-basket index.
3. Create the `line_items` migration with the four references, quantity constraint, foreign keys, and unique basket/variant index.
4. Add `Basket` associations, status validation, and active-basket scope.
5. Add `LineItem` associations, structural validations, accepted-price helpers, and derived change/unavailability predicates.
6. Add inverse associations to `Bucket` and `Person` where required by application query paths.
7. Implement active-basket lookup, add, quantity change, refresh, and remove operations.
8. Add basket authorization scoped to the current person and bucket.
9. Add controllers/routes and a basket view that presents unchanged, changed, price-changed, and unavailable states.
10. Add focused model, operation, controller, and system tests.
11. Run the focused test files, then the complete Rails test suite in Docker.

## Test Coverage

### Basket model

- belongs to its bucket and person
- only one active basket exists per bucket/person pair
- valid lifecycle transitions preserve `checked_out_at` invariants
- line items are removed when an unconverted operational basket is destroyed

### Line item model

- accepts a current product/variant recording and revision set
- rejects non-product and non-variant recording types
- rejects recordings from a different bucket
- rejects a variant recording whose parent is not the product recording
- rejects zero and negative quantities
- derives accepted unit price and total from the variant revision
- detects product revision changes
- detects variant revision and price changes
- detects discarded product and variant recordings
- detects a changed product/variant parent relationship

### Domain operations

- safely finds or creates the single active basket
- adds a new variant line with current revisions
- increments an existing line instead of duplicating it
- refreshes a stale existing line when it is explicitly added again
- changes quantity without silently refreshing revisions
- refreshes both revisions atomically
- rejects refresh for unavailable items
- removes a line from an active basket
- rejects mutations on checked-out or abandoned baskets

### Request and system behavior

- basket access is scoped to the current person and bucket
- unchanged lines show accepted details and totals
- changed lines show the relevant comparison
- price changes show old and current prices
- unavailable lines cannot proceed to checkout
- explicit refresh accepts the current product and variant revisions

### Concurrency

- concurrent active-basket creation resolves to one basket
- concurrent adds for the same variant resolve to one line with the correct quantity
- a catalog update during refresh cannot produce mismatched accepted revisions
- the future checkout check cannot pass while a locked recording changes revision

Run tests through Docker, for example:

```bash
docker compose exec web rails test test/models/basket_test.rb
docker compose exec web rails test test/models/line_item_test.rb
docker compose exec web rails test test/services/baskets
docker compose exec web rails test
```

Adjust service test paths to the final operation naming convention.

## Out of Scope

- order and order-item schema or implementation
- checkout and payment integration
- inventory reservation or stock allocation
- promotions, tax, shipping, and price-list rules
- multi-currency catalog pricing
- guest or anonymous basket ownership
- abandoned-basket cleanup policy
- preserving baskets as financial or audit records after checkout

These concerns should build on the basket boundary rather than changing the stable-identity and accepted-revision model.

## Completion Criteria

- A person can have one active basket per bucket.
- A line captures both stable catalog recordings and both accepted immutable revisions.
- Basket prices are derived from accepted variant revisions with GBP as the centralized initial currency.
- Product, variant, price, discard, and parent changes are detected without stored stale flags.
- Lines only accept current revisions through explicit add or refresh operations.
- Basket operations are transactionally safe and reject mutations after the basket leaves the active state.
- The implementation is covered by focused tests and the complete Rails test suite passes.
