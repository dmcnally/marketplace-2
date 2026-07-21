class Admin::ArticlesController < ApplicationController
  layout "management"

  before_action :require_bucket_admin

  def index
    @recordings = Current.bucket.recordings
                               .kept
                               .articles
                               .includes(:recordable)
                               .order(created_at: :desc)
  end

  private

  def require_bucket_admin
    head :forbidden unless Current.person&.admin_of?(Current.bucket)
  end
end
