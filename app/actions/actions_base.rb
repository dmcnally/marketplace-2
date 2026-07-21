class ActionsBase
  def initialize(view:, person:, bucket:)
    @view = view
    @person = person
    @bucket = bucket
  end

  private

  attr_reader :view, :person, :bucket

  def person_allowed_to?(action, recordable)
    policy = policy(recordable)
    method_name = :"can_#{action}?"
    return false unless policy&.respond_to?(method_name)

    recordable.is_a?(Class) ? policy.public_send(method_name) : policy.public_send(method_name, recordable)
  end

  def policy(recordable)
    policy_class = policy_class_for(recordable)
    return unless policy_class

    policy_class.new(person:, bucket:)
  end

  def policy_class_for(recordable)
    "#{recordable_type_for(recordable)}Policy".safe_constantize
  end

  def recordable_type_for(recordable)
    return recordable.name if recordable.is_a?(Class)

    recordable.recordable_type
  end
end
