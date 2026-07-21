class Admin::ProductActions < ActionsBase
  def new_link
    return unless person_allowed_to?(:create, Product)

    view.link_to "New Product", view.new_admin_product_path, class: "btn btn--primary"
  end

  def show_link_for(recording)
    return unless person_allowed_to?(:show, recording)

    view.link_to recording.recordable.title,
                 view.admin_product_path(recording),
                 class: "admin-product-list__title-link"
  end

  def edit_link_for(recording)
    return unless person_allowed_to?(:edit, recording)

    view.link_to "Edit", view.edit_admin_product_path(recording), class: "btn btn--primary"
  end

  def delete_button_for(recording)
    return unless person_allowed_to?(:delete, recording)

    view.link_to "Delete",
                 view.admin_product_path(recording),
                 class: "btn btn--danger",
                 data: {
                   turbo_method: :delete,
                   turbo_confirm: "Are you sure you want to delete this product?"
                 }
  end

  def index_back_link
    view.link_to "&larr; Back to Products".html_safe,
                 view.admin_products_path,
                 class: "back-link"
  end

  def form_cancel_link_for(recording = nil)
    path = recording ? view.admin_product_path(recording) : view.admin_products_path

    view.link_to "Cancel", path, class: "btn btn--secondary"
  end
end
