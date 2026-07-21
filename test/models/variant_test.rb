require "test_helper"

class VariantTest < ActiveSupport::TestCase
  test "is a child recordable of a product recording" do
    product_recording = Current.bucket.recordings.create!(recordable: Product.new(title: "Product"))
    variant = Variant.new(
      name: "Standard",
      description: "Short description",
      body: "Variant body",
      price_in_minor_currency: 1_299
    )
    variant_recording = product_recording.children.create!(recordable: variant)

    assert_equal product_recording, variant_recording.parent
    assert_equal variant, variant_recording.recordable
    assert_equal "Variant", variant_recording.recordable_type
    assert_equal [ "body", "description", "id", "name", "price_in_minor_currency" ], Variant.column_names.sort
  end

  test "requires a name and a non-negative integer price" do
    variant = Variant.new(price_in_minor_currency: -1)

    refute variant.valid?
    assert_includes variant.errors[:name], "can't be blank"
    assert_includes variant.errors[:price_in_minor_currency], "must be greater than or equal to 0"
  end
end
