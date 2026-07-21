require "test_helper"

class Admin::ProductActionsTest < ActiveSupport::TestCase
  setup do
    @bucket = Current.bucket
    @person = Current.person
    @recording = @bucket.recordings.create!(recordable: Product.new(title: "Test Product"))
    @view = FakeAdminProductsView.new
  end

  test "product actions render for bucket admins" do
    Membership.create!(person: @person, bucket: @bucket, role: :admin)
    actions = Admin::ProductActions.new(view: @view, person: @person, bucket: @bucket)

    assert actions.new_link
    assert actions.show_link_for(@recording)
    assert actions.edit_link_for(@recording)
    assert actions.delete_button_for(@recording)
  end

  test "product actions do not render for non-admin bucket members" do
    Membership.create!(person: @person, bucket: @bucket, role: :editor)
    actions = Admin::ProductActions.new(view: @view, person: @person, bucket: @bucket)

    assert_nil actions.new_link
    assert_nil actions.show_link_for(@recording)
    assert_nil actions.edit_link_for(@recording)
    assert_nil actions.delete_button_for(@recording)
  end

  class FakeAdminProductsView
    def link_to(label, path, options = {})
      { label:, path:, options: }
    end

    def new_admin_product_path
      "/admin/products/new"
    end

    def admin_products_path
      "/admin/products"
    end

    def admin_product_path(product)
      "/admin/products/#{product.id}"
    end

    def edit_admin_product_path(product)
      "/admin/products/#{product.id}/edit"
    end
  end
end
