require "test_helper"

class Admin::VariantActionsTest < ActiveSupport::TestCase
  setup do
    @bucket = Current.bucket
    @person = Current.person
    @product_recording = @bucket.recordings.create!(recordable: Product.new(title: "Product"))
    @variant_recording = @product_recording.children.create!(
      recordable: Variant.new(name: "Standard", price_in_minor_currency: 1_000)
    )
    @view = FakeAdminVariantsView.new
  end

  test "variant actions render for bucket admins" do
    Membership.create!(person: @person, bucket: @bucket, role: :admin)
    actions = Admin::VariantActions.new(view: @view, person: @person, bucket: @bucket)

    assert actions.new_link_for(@product_recording)
    assert actions.edit_link_for(@product_recording, @variant_recording)
    assert actions.delete_button_for(@product_recording, @variant_recording)
  end

  test "variant actions do not render for non-admin bucket members" do
    Membership.create!(person: @person, bucket: @bucket, role: :editor)
    actions = Admin::VariantActions.new(view: @view, person: @person, bucket: @bucket)

    assert_nil actions.new_link_for(@product_recording)
    assert_nil actions.edit_link_for(@product_recording, @variant_recording)
    assert_nil actions.delete_button_for(@product_recording, @variant_recording)
  end

  class FakeAdminVariantsView
    def link_to(label, path, options = {})
      { label:, path:, options: }
    end

    def new_admin_product_variant_path(product)
      "/admin/products/#{product.id}/variants/new"
    end

    def edit_admin_product_variant_path(product, variant)
      "/admin/products/#{product.id}/variants/#{variant.id}/edit"
    end

    def admin_product_variant_path(product, variant)
      "/admin/products/#{product.id}/variants/#{variant.id}"
    end

    def admin_product_path(product)
      "/admin/products/#{product.id}"
    end
  end
end
