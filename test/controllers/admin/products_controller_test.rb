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

      get admin_product_path(recording)

      assert_response :success
      assert_select "h1", "Test Product"
      assert_select ".product-detail__body", text: /Detailed body/
      assert_select "a[href='#{edit_admin_product_path(recording)}']", "Edit"
      assert_select "a[data-turbo-method='delete']", "Delete"
    end

    test "create persists a product recording" do
      assert_difference -> { Recording.products.count }, 1 do
        post admin_products_path, params: { product: { title: "Created Product", body: "Created body" } }
      end

      recording = Recording.products.order(:created_at).last
      assert_redirected_to admin_product_path(recording)
      assert_equal "Created Product", recording.recordable.title
    end

    test "create renders validation errors" do
      assert_no_difference -> { Recording.products.count } do
        post admin_products_path, params: { product: { title: "", body: "Body" } }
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

      delete admin_product_path(recording)

      assert_redirected_to admin_products_path
      assert recording.reload.discarded?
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
  end
end
