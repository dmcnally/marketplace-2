require "test_helper"

class BucketTest < ActiveSupport::TestCase
  test "name is required" do
    bucket = Bucket.new

    refute bucket.valid?
    assert_includes bucket.errors[:name], "can't be blank"
  end

  test "name must be unique" do
    bucket = Bucket.new(name: buckets(:default).name)

    refute bucket.valid?
    assert_includes bucket.errors[:name], "has already been taken"
  end

  test "operations returns the reserved operations bucket" do
    assert_equal buckets(:operations), Bucket.operations
    assert buckets(:operations).operations?
    assert buckets(:operations).system?
    refute buckets(:default).operations?
  end

  test "identity returns the reserved identity bucket" do
    assert_equal buckets(:identity), Bucket.identity
    assert buckets(:identity).identity?
    assert buckets(:identity).system?
    refute buckets(:default).identity?
  end

  test "content excludes system buckets" do
    assert_includes Bucket.content, buckets(:default)
    refute_includes Bucket.content, buckets(:operations)
    refute_includes Bucket.content, buckets(:identity)
  end

  test "operations bucket name cannot change" do
    bucket = buckets(:operations)
    bucket.name = "Operations Team"

    refute bucket.valid?
    assert_includes bucket.errors[:name], "can't be changed for the operations bucket"
  end

  test "identity bucket name cannot change" do
    bucket = buckets(:identity)
    bucket.name = "Identity Team"

    refute bucket.valid?
    assert_includes bucket.errors[:name], "can't be changed for the identity bucket"
  end
end
