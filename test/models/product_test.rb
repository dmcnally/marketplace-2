require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "is a recordable with title and body content" do
    product = Product.new(title: "Test Product", body: "Product body")
    recording = Current.bucket.recordings.create!(recordable: product)

    assert_equal product, recording.recordable
    assert_equal "Product", recording.recordable_type
    assert_equal [ "body", "id", "title" ], Product.column_names.sort
  end

  test "requires a title" do
    product = Product.new(body: "Product body")

    refute product.valid?
    assert_includes product.errors[:title], "can't be blank"
  end
end
