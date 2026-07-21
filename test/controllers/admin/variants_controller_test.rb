require "test_helper"

module Admin
  class VariantsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @user = users(:two)
      @bucket = buckets(:default)
      Membership.create!(person: @user.person, bucket: @bucket, role: :admin)
      sign_in_as @user
      @product_recording = @bucket.recordings.create!(recordable: Product.new(title: "Product"))
    end

    test "new renders the nested variant form" do
      get new_admin_product_variant_path(@product_recording)

      assert_response :success
      assert_select "h1", "New Variant"
      assert_select "form[action='#{admin_product_variants_path(@product_recording)}']"
    end

    test "create adds a child variant recording" do
      assert_difference -> { @product_recording.children.variants.count }, 1 do
        post admin_product_variants_path(@product_recording), params: { variant: variant_params }
      end

      variant_recording = @product_recording.children.variants.last
      assert_redirected_to admin_product_path(@product_recording)
      assert_equal @product_recording, variant_recording.parent
      assert_equal "Large", variant_recording.recordable.name
      assert_equal 2_499, variant_recording.recordable.price_in_minor_currency
    end

    test "create renders validation errors" do
      assert_no_difference -> { Recording.variants.count } do
        post admin_product_variants_path(@product_recording), params: {
          variant: variant_params.merge(name: "", price_in_minor_currency: -1)
        }
      end

      assert_response :unprocessable_entity
      assert_select ".form-errors"
    end

    test "update replaces immutable variant content" do
      variant_recording = create_variant_recording(name: "Original")
      original_variant = variant_recording.recordable

      patch admin_product_variant_path(@product_recording, variant_recording), params: {
        variant: variant_params.merge(name: "Updated")
      }

      assert_redirected_to admin_product_path(@product_recording)
      assert_equal "Updated", variant_recording.reload.recordable.name
      refute_equal original_variant.id, variant_recording.recordable.id
      assert_equal "Original", original_variant.reload.name
    end

    test "destroy discards the variant recording" do
      variant_recording = create_variant_recording

      delete admin_product_variant_path(@product_recording, variant_recording)

      assert_redirected_to admin_product_path(@product_recording)
      assert variant_recording.reload.discarded?
    end

    test "a variant cannot be accessed through a different product parent" do
      variant_recording = create_variant_recording
      other_product = @bucket.recordings.create!(recordable: Product.new(title: "Other Product"))

      get edit_admin_product_variant_path(other_product, variant_recording)

      assert_response :not_found
    end

    test "non-admin members cannot create or update variants" do
      variant_recording = create_variant_recording
      Membership.find_by!(person: @user.person, bucket: @bucket).update!(role: :editor)

      post admin_product_variants_path(@product_recording), params: { variant: variant_params }
      assert_response :forbidden

      patch admin_product_variant_path(@product_recording, variant_recording), params: {
        variant: variant_params.merge(name: "Forbidden")
      }
      assert_response :forbidden
      assert_equal "Large", variant_recording.reload.recordable.name
    end

    private

    def create_variant_recording(name: "Large")
      @product_recording.children.create!(recordable: Variant.new(**variant_params.symbolize_keys.merge(name:)))
    end

    def variant_params
      {
        name: "Large",
        description: "Short description",
        body: "Detailed body",
        price_in_minor_currency: 2_499
      }
    end
  end
end
