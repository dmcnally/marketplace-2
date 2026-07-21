require "test_helper"

class ProductPolicyTest < ActiveSupport::TestCase
  setup do
    @bucket = Current.bucket
    @person = Current.person
    @recording = @bucket.recordings.create!(recordable: Product.new(title: "Test Product"))
  end

  test "all actions allow bucket admins" do
    Membership.create!(person: @person, bucket: @bucket, role: :admin)

    assert policy.can_index?
    assert policy.can_show?(@recording)
    assert policy.can_create?
    assert policy.can_edit?(@recording)
    assert policy.can_delete?(@recording)
  end

  test "all actions deny bucket editors" do
    Membership.create!(person: @person, bucket: @bucket, role: :editor)

    refute policy.can_index?
    refute policy.can_show?(@recording)
    refute policy.can_create?
    refute policy.can_edit?(@recording)
    refute policy.can_delete?(@recording)
  end

  test "record actions reject non-product recordings" do
    article_recording = @bucket.recordings.create!(recordable: Article.new(title: "Article"))

    assert_raises(ArgumentError) { policy.can_show?(article_recording) }
    assert_raises(ArgumentError) { policy.can_edit?(article_recording) }
    assert_raises(ArgumentError) { policy.can_delete?(article_recording) }
  end

  private

  def policy
    ProductPolicy.new(person: @person, bucket: @bucket)
  end
end
