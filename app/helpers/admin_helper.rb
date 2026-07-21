module AdminHelper
  def admin_actions
    @admin_actions ||= Admin::Actions.new(view: self, person: Current.person, bucket: Current.bucket)
  end

  def admin_sidebar_actions
    @admin_sidebar_actions ||= Admin::SidebarActions.new(view: self, person: Current.person, bucket: Current.bucket)
  end

  def admin_invitation_actions
    @admin_invitation_actions ||= Admin::InvitationActions.new(view: self, person: Current.person, bucket: Current.bucket)
  end

  def admin_product_actions
    @admin_product_actions ||= Admin::ProductActions.new(view: self, person: Current.person, bucket: Current.bucket)
  end

  def admin_variant_actions
    @admin_variant_actions ||= Admin::VariantActions.new(view: self, person: Current.person, bucket: Current.bucket)
  end
end
