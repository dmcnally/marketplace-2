class Bucket < ApplicationRecord
  OPERATIONS_NAME = "operations"
  IDENTITY_NAME = "identity"
  SYSTEM_NAMES = [ OPERATIONS_NAME, IDENTITY_NAME ].freeze

  has_many :recordings, dependent: :restrict_with_exception
  has_many :events, dependent: :restrict_with_exception
  has_many :memberships, dependent: :destroy
  has_many :membership_invites, dependent: :destroy
  has_many :people, through: :memberships

  scope :content, -> { where.not(name: SYSTEM_NAMES) }

  validates :name, presence: true, uniqueness: true
  validate :system_name_cannot_change, if: :will_save_change_to_name?

  def self.operations
    find_by(name: OPERATIONS_NAME)
  end

  def self.identity
    find_by(name: IDENTITY_NAME)
  end

  def operations?
    name == OPERATIONS_NAME
  end

  def identity?
    name == IDENTITY_NAME
  end

  def system?
    SYSTEM_NAMES.include?(name)
  end

  def content?
    !system?
  end

  private

  def system_name_cannot_change
    return unless SYSTEM_NAMES.include?(name_in_database) && name != name_in_database

    errors.add(:name, "can't be changed for the #{name_in_database} bucket")
  end
end
