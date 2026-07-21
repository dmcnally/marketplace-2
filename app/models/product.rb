class Product < ApplicationRecord
  include Recordable

  validates :title, presence: true
end
