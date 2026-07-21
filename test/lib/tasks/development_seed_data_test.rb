require "test_helper"
require "rake"

load Rails.root.join("lib/tasks/development_seed_data.rake")

class DevelopmentSeedDataTest < ActiveSupport::TestCase
  test "product seeds are idempotent and belong to the default bucket" do
    default_bucket = buckets(:default)
    other_bucket = Bucket.create!(name: "Unseeded")

    seed_products

    assert_equal 10, default_bucket.recordings.kept.products.count
    assert_equal 0, other_bucket.recordings.kept.products.count

    assert_no_difference [ -> { Product.count }, -> { Recording.products.count } ] do
      seed_products
    end
  end
end
