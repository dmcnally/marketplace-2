class Operations::DashboardsController < Operations::BaseController
  def show
    @bucket_count = Bucket.count
    @user_count = User.count
  end
end
