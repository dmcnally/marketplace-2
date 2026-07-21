require "test_helper"

class Operations::ActionsTest < ActiveSupport::TestCase
  setup do
    @view = FakeOperationsView.new
    Membership.create!(person: Current.person, bucket: buckets(:operations), role: :admin)
  end

  test "banner exit bucket button renders for operators with a selected bucket" do
    actions = Operations::Actions.new(view: @view, person: Current.person, bucket: Current.bucket)

    assert_equal(
      {
        label: "Exit Bucket",
        path: "/buckets/#{Current.bucket.id}/switch",
        options: {
          method: :delete,
          class: "operator-banner__link operator-banner__button",
          form_class: "operator-banner__form"
        }
      },
      actions.banner_exit_bucket_button
    )
  end

  test "banner exit bucket button does not render without a selected bucket" do
    actions = Operations::Actions.new(view: @view, person: Current.person, bucket: nil)

    assert_nil actions.banner_exit_bucket_button
  end

  test "banner exit bucket button does not render for guests" do
    actions = Operations::Actions.new(view: @view, person: GuestPerson.new, bucket: Current.bucket)

    assert_nil actions.banner_exit_bucket_button
  end

  class FakeOperationsView
    def button_to(label, path, options = {})
      { label:, path:, options: }
    end

    def bucket_switch_path(bucket)
      "/buckets/#{bucket.id}/switch"
    end
  end
end
