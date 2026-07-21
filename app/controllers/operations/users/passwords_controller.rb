class Operations::Users::PasswordsController < Operations::BaseController
  def create
    user = User.find(params[:user_id])
    PasswordsMailer.reset(user).deliver_later

    redirect_to operations_user_path(user), notice: "Password reset instructions sent."
  end
end
