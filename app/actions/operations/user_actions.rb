class Operations::UserActions
  def initialize(view:, person:)
    @view = view
    @person = person
  end

  def index_link
    return unless operator?

    view.link_to "Users", view.operations_users_path, class: "btn btn--primary"
  end

  def show_link_for(user)
    return unless operator?

    view.link_to "View", view.operations_user_path(user), class: "btn btn--secondary"
  end

  def password_reset_button_for(user)
    return unless operator?

    view.button_to "Reset Password",
                   view.operations_user_password_path(user),
                   method: :post,
                   class: "btn btn--danger",
                   form_class: "user-detail__action-form",
                   form: { data: { turbo_confirm: "Send password reset instructions to #{user.email_address}?" } }
  end

  private

  attr_reader :view, :person

  def operator?
    person.operator?
  end
end
