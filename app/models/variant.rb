class Variant < ApplicationRecord
  include Recordable

  validates :name, presence: true
  validates :price_in_minor_currency,
            presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
