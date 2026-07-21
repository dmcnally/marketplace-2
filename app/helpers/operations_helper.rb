module OperationsHelper
  def operations_bucket_actions
    @operations_bucket_actions ||= Operations::BucketActions.new(view: self, person: Current.person)
  end

  def operations_user_actions
    @operations_user_actions ||= Operations::UserActions.new(view: self, person: Current.person)
  end

  def operations_actions
    @operations_actions ||= Operations::Actions.new(view: self, person: Current.person, bucket: Current.bucket)
  end

  def operations_sidebar_actions
    @operations_sidebar_actions ||= Operations::SidebarActions.new(view: self, person: Current.person, bucket: Current.bucket)
  end
end
