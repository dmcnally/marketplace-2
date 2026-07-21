require "test_helper"

class VariantPolicyTest < ActiveSupport::TestCase
  setup do
    @bucket = Current.bucket
    @person = Current.person
    @product_recording = @bucket.recordings.create!(recordable: Product.new(title: "Product"))
    @variant_recording = @product_recording.children.create!(
      recordable: Variant.new(name: "Standard", price_in_minor_currency: 1_000)
    )
  end

  test "all actions allow bucket admins" do
    Membership.create!(person: @person, bucket: @bucket, role: :admin)

    assert policy.can_create?(@product_recording)
    assert policy.can_edit?(@variant_recording)
    assert policy.can_delete?(@variant_recording)
  end

  test "all actions deny bucket editors" do
    Membership.create!(person: @person, bucket: @bucket, role: :editor)

    refute policy.can_create?(@product_recording)
    refute policy.can_edit?(@variant_recording)
    refute policy.can_delete?(@variant_recording)
  end

  test "create rejects a non-product parent" do
    article_recording = @bucket.recordings.create!(recordable: Article.new(title: "Article"))

    assert_raises(ArgumentError) { policy.can_create?(article_recording) }
  end

  test "write actions reject non-variant recordings" do
    assert_raises(ArgumentError) { policy.can_edit?(@product_recording) }
    assert_raises(ArgumentError) { policy.can_delete?(@product_recording) }
  end

  private

  def policy
    VariantPolicy.new(person: @person, bucket: @bucket)
  end
end
