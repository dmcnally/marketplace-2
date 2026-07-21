class Admin::VariantActions < ActionsBase
  def new_link_for(product_recording)
    return unless variant_policy.can_create?(product_recording)

    view.link_to "New Variant",
                 view.new_admin_product_variant_path(product_recording),
                 class: "btn btn--primary"
  end

  def edit_link_for(product_recording, variant_recording)
    return unless variant_policy.can_edit?(variant_recording)

    view.link_to "Edit",
                 view.edit_admin_product_variant_path(product_recording, variant_recording),
                 class: "btn btn--secondary"
  end

  def delete_button_for(product_recording, variant_recording)
    return unless variant_policy.can_delete?(variant_recording)

    view.link_to "Delete",
                 view.admin_product_variant_path(product_recording, variant_recording),
                 class: "btn btn--danger",
                 data: {
                   turbo_method: :delete,
                   turbo_confirm: "Are you sure you want to delete this variant?"
                 }
  end

  def product_back_link_for(product_recording)
    view.link_to "&larr; Back to Product".html_safe,
                 view.admin_product_path(product_recording),
                 class: "back-link"
  end

  def form_cancel_link_for(product_recording)
    view.link_to "Cancel", view.admin_product_path(product_recording), class: "btn btn--secondary"
  end

  private

  def variant_policy
    VariantPolicy.new(person:, bucket:)
  end
end
