class Admin::DashboardsController < ApplicationController
  layout "management"

  before_action :require_bucket_admin

  def show
    @member_count = Current.bucket.memberships.count
    @sent_invitation_count = Current.bucket.membership_invites.select(&:active?).count
  end

  private

  def require_bucket_admin
    head :forbidden unless Current.person&.admin_of?(Current.bucket)
  end
end
