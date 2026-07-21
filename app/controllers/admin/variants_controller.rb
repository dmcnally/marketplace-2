class Admin::VariantsController < ApplicationController
  layout "management"

  before_action :set_product_recording
  before_action :set_variant_recording, only: %i[ edit update destroy ]
  before_action :authorize_variant_creation, only: %i[ new create ]
  before_action :authorize_variant_editing, only: %i[ edit update ]
  before_action :authorize_variant_deletion, only: :destroy

  def new
    @variant = Variant.new
  end

  def create
    @variant = Variant.new(variant_params)
    @variant_recording = @product_recording.children.build(recordable: @variant)

    if @variant_recording.save
      redirect_to admin_product_path(@product_recording), notice: "Variant was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @variant = @variant_recording.recordable
  end

  def update
    @variant_recording.recordable = Variant.new(variant_params)

    if @variant_recording.save
      redirect_to admin_product_path(@product_recording), notice: "Variant was successfully updated."
    else
      @variant = @variant_recording.recordable
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @variant_recording.discard!
    redirect_to admin_product_path(@product_recording),
                notice: "Variant was successfully deleted.",
                status: :see_other
  end

  private

  def set_product_recording
    @product_recording = recordings.kept.products.find(params[:product_id])
  end

  def set_variant_recording
    @variant_recording = @product_recording.children.kept.variants.find(params[:id])
  end

  def variant_params
    params.require(:variant).permit(:name, :description, :body, :price_in_minor_currency)
  end

  def authorize_variant_creation
    head :forbidden unless variant_policy.can_create?(@product_recording)
  end

  def authorize_variant_editing
    head :forbidden unless variant_policy.can_edit?(@variant_recording)
  end

  def authorize_variant_deletion
    head :forbidden unless variant_policy.can_delete?(@variant_recording)
  end

  def variant_policy
    VariantPolicy.new(person: Current.person, bucket: Current.bucket)
  end
end
