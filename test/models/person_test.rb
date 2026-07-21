require "test_helper"

class PersonTest < ActiveSupport::TestCase
  test "operator? returns true for operations bucket admins" do
    Membership.create!(person: Current.person, bucket: buckets(:operations), role: :admin)

    assert Current.person.operator?
  end

  test "operator? returns false for non-admin operations bucket members" do
    Membership.create!(person: Current.person, bucket: buckets(:operations), role: :editor)

    refute Current.person.operator?
  end

  test "operator? returns false without operations bucket membership" do
    refute Current.person.operator?
  end

  test "preferred_content_bucket returns the requested content bucket membership" do
    first_bucket = Bucket.create!(name: "First")
    second_bucket = Bucket.create!(name: "Second")
    Membership.create!(person: Current.person, bucket: first_bucket, role: :viewer)
    Membership.create!(person: Current.person, bucket: second_bucket, role: :viewer)

    assert_equal second_bucket, Current.person.preferred_content_bucket(second_bucket.id)
  end

  test "preferred_content_bucket excludes operations bucket preferences" do
    content_bucket = Bucket.create!(name: "Content")
    Membership.create!(person: Current.person, bucket: content_bucket, role: :viewer)

    assert_equal content_bucket, Current.person.preferred_content_bucket(buckets(:operations).id)
  end

  test "preferred_content_bucket excludes identity bucket preferences" do
    content_bucket = Bucket.create!(name: "Identity Excluded Content")
    Membership.create!(person: Current.person, bucket: content_bucket, role: :viewer)

    assert_equal content_bucket, Current.person.preferred_content_bucket(buckets(:identity).id)
  end

  test "preferred_content_bucket falls back when the requested bucket is unavailable" do
    content_bucket = Bucket.create!(name: "Available")
    unavailable_bucket = Bucket.create!(name: "Unavailable")
    Membership.create!(person: Current.person, bucket: content_bucket, role: :viewer)

    assert_equal content_bucket, Current.person.preferred_content_bucket(unavailable_bucket.id)
  end

  test "preferred_content_bucket returns nil without content memberships" do
    assert_nil Current.person.preferred_content_bucket(buckets(:operations).id)
  end

  test "identity bucket is not switchable content" do
    Membership.create!(person: Current.person, bucket: buckets(:identity), role: :admin)

    refute Current.person.switchable_content_bucket?(buckets(:identity))
  end

  test "preferred_content_bucket lets operators select any content bucket" do
    content_bucket = Bucket.create!(name: "Operator Selected")
    Membership.create!(person: Current.person, bucket: buckets(:operations), role: :admin)

    assert_equal content_bucket, Current.person.preferred_content_bucket(content_bucket.id)
  end

  test "preferred_content_bucket does not implicitly select a content bucket for operators" do
    Bucket.create!(name: "Operator Available")
    Membership.create!(person: Current.person, bucket: buckets(:operations), role: :admin)

    assert_nil Current.person.preferred_content_bucket(nil)
  end
end
