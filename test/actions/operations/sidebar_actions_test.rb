require "test_helper"

class Operations::SidebarActionsTest < ActiveSupport::TestCase
  setup do
    @view = FakeOperationsSidebarView.new
  end

  test "dashboard link renders active for dashboard path" do
    @view.current_path = "/operations/dashboard"
    actions = Operations::SidebarActions.new(view: @view, person: Current.person, bucket: Current.bucket)

    assert_equal(
      {
        label: "Dashboard",
        path: "/operations",
        options: { class: [ "management-sidebar__link", "management-sidebar__link--active" ] }
      },
      actions.dashboard_link
    )
  end

  test "buckets link renders active for buckets controller" do
    @view.controller_path = "operations/buckets"
    actions = Operations::SidebarActions.new(view: @view, person: Current.person, bucket: Current.bucket)

    assert_equal(
      {
        label: "Buckets",
        path: "/operations/buckets",
        options: { class: [ "management-sidebar__link", "management-sidebar__link--active" ] }
      },
      actions.buckets_link
    )
  end

  test "users link renders active for users controller" do
    @view.controller_path = "operations/users"
    actions = Operations::SidebarActions.new(view: @view, person: Current.person, bucket: Current.bucket)

    assert_equal(
      {
        label: "Users",
        path: "/operations/users",
        options: { class: [ "management-sidebar__link", "management-sidebar__link--active" ] }
      },
      actions.users_link
    )
  end

  class FakeOperationsSidebarView
    attr_accessor :controller_path, :current_path

    def link_to(label, path, options = {})
      { label:, path:, options: }
    end

    def current_page?(path)
      current_path == path
    end

    def operations_root_path
      "/operations"
    end

    def operations_dashboard_path
      "/operations/dashboard"
    end

    def operations_buckets_path
      "/operations/buckets"
    end

    def operations_users_path
      "/operations/users"
    end
  end
end
