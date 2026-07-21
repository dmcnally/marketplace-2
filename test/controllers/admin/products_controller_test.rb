require "test_helper"

module Admin
  class ProductsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @user = users(:two)
      @bucket = buckets(:default)
      Membership.create!(person: @user.person, bucket: @bucket, role: :admin)
      sign_in_as @user
    end

    test "index lists kept products from the current bucket" do
      older = create_product_recording(title: "Older Product", body: "Older first line\nSecond line")
      newer = create_product_recording(title: "Newer Product", body: "\nNewer first line\nSecond line")
      discarded = create_product_recording(title: "Discarded Product")
      discarded.discard!
      other_bucket = Bucket.create!(name: "Other Product Bucket")
      other_bucket.recordings.create!(recordable: Product.new(title: "Other Product"))

      get admin_products_path

      assert_response :success
      assert_select "h1", "Products"
      assert_select ".management-sidebar__link--active", "Products"
      assert_select ".admin-product-list__item", count: 2
      assert_select ".admin-product-list__item:first-child .admin-product-list__title", "Newer Product"
      assert_select ".admin-product-list__item:first-child .admin-product-list__summary", "Newer first line"
      assert_select "a[href='#{admin_product_path(newer)}']", "Newer Product"
      assert_select "a[href='#{admin_product_path(older)}']", "Older Product"
      assert_select ".admin-product-list__title", text: "Discarded Product", count: 0
      assert_select ".admin-product-list__title", text: "Other Product", count: 0
    end

    test "show renders product details and actions" do
      recording = create_product_recording(body: "Detailed body")
      variant_recording = recording.children.create!(
        recordable: Variant.new(
          name: "Standard",
          description: "Variant description",
          body: "Variant body",
          price_in_minor_currency: 1_999
        )
      )

      get admin_product_path(recording)

      assert_response :success
      assert_select "h1", "Test Product"
      assert_select ".product-detail__body", text: /Detailed body/
      assert_select "a[href='#{edit_admin_product_path(recording)}']", "Edit"
      assert_select "a[data-turbo-method='delete']", "Delete"
      assert_select ".variant-list__name", "Standard"
      assert_select ".variant-list__description", "Variant description"
      assert_select ".variant-list__body", text: /Variant body/
      assert_select ".variant-list__price-value", "1999"
      assert_select "a[href='#{edit_admin_product_variant_path(recording, variant_recording)}']", "Edit"
    end

    test "create atomically persists a product and its initial variant recording" do
      assert_difference [ -> { Recording.products.count }, -> { Recording.variants.count } ], 1 do
        post admin_products_path, params: { product: product_params }
      end

      recording = Recording.products.order(:created_at).last
      variant_recording = recording.children.variants.first
      assert_redirected_to admin_product_path(recording)
      assert_equal "Created Product", recording.recordable.title
      assert_equal recording, variant_recording.parent
      assert_equal "Standard", variant_recording.recordable.name
      assert_equal 1_299, variant_recording.recordable.price_in_minor_currency
    end

    test "create does not persist either recording when the initial variant is invalid" do
      assert_no_difference [ -> { Recording.products.count }, -> { Recording.variants.count } ] do
        post admin_products_path, params: {
          product: product_params.deep_merge(variant: { name: "", price_in_minor_currency: -1 })
        }
      end

      assert_response :unprocessable_entity
      assert_select ".form-errors"
    end

    test "update replaces immutable product content" do
      recording = create_product_recording(title: "Original Product")
      original_product = recording.recordable

      patch admin_product_path(recording), params: {
        product: { title: "Updated Product", body: "Updated body" }
      }

      assert_redirected_to admin_product_path(recording)
      assert_equal "Updated Product", recording.reload.recordable.title
      refute_equal original_product.id, recording.recordable.id
      assert_equal "Original Product", original_product.reload.title
    end

    test "destroy discards the recording" do
      recording = create_product_recording
      variant_recording = recording.children.create!(
        recordable: Variant.new(name: "Standard", price_in_minor_currency: 1_299)
      )

      delete admin_product_path(recording)

      assert_redirected_to admin_products_path
      assert recording.reload.discarded?
      assert variant_recording.reload.discarded?
    end

    test "non-admin members are forbidden" do
      Membership.find_by!(person: @user.person, bucket: @bucket).update!(role: :editor)

      get admin_products_path

      assert_response :forbidden
    end

    test "guests are redirected to sign in" do
      sign_out

      get admin_products_path

      assert_redirected_to new_session_path
    end

    private

    def create_product_recording(title: "Test Product", body: "Product body")
      @bucket.recordings.create!(recordable: Product.new(title:, body:))
    end

    def product_params
      {
        title: "Created Product",
        body: "Created body",
        variant: {
          name: "Standard",
          description: "Initial description",
          body: "Initial body",
          price_in_minor_currency: 1_299
        }
      }
    end
  end
end
