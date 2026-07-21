class Product < ApplicationRecord
  include Recordable

  validates :title, presence: true

  def before_discard(recording)
    recording.children.kept.find_each(&:discard!)
  end
end
