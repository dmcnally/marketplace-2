class Operations::BaseController < ::ApplicationController
  layout "management"

  skip_before_action :require_current_bucket
  before_action :require_operator

  private

  def require_operator
    head :forbidden unless Current.person&.operator?
  end
end
