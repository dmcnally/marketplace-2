class Admin::ProductsController < ApplicationController
  layout "management"

  before_action :set_recording, only: %i[ show edit update destroy ]
  before_action :authorize_product_listing, only: :index
  before_action :authorize_product_viewing, only: :show
  before_action :authorize_product_creation, only: %i[ new create ]
  before_action :authorize_product_editing, only: %i[ edit update ]
  before_action :authorize_product_deletion, only: :destroy

  def index
    @recordings = recordings.kept.products.includes(:recordable).order(created_at: :desc)
  end

  def show
    @variant_recordings = @recording.children.kept.variants.includes(:recordable).order(created_at: :asc)
  end

  def new
    @product = Product.new
    @variant = Variant.new
  end

  def create
    @product = Product.new(product_attributes)
    @variant = Variant.new(variant_attributes)
    @recording = recordings.build(recordable: @product)
    @variant_recording = @recording.children.build(recordable: @variant, bucket: @recording.bucket)
    return head :forbidden unless variant_policy.can_create?(@recording)

    if save_product_with_initial_variant
      redirect_to admin_product_path(@recording), notice: "Product was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product = @recording.recordable
  end

  def update
    @recording.recordable = Product.new(product_attributes)

    if @recording.save
      redirect_to admin_product_path(@recording), notice: "Product was successfully updated."
    else
      @product = @recording.recordable
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @recording.discard!
    redirect_to admin_products_path, notice: "Product was successfully deleted.", status: :see_other
  end

  private

  def set_recording
    @recording = recordings.kept.products.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:title, :body, variant: %i[ name description body price_in_minor_currency ])
  end

  def product_attributes
    product_params.except(:variant)
  end

  def variant_attributes
    product_params.fetch(:variant, {})
  end

  def save_product_with_initial_variant
    return false unless @recording.valid? && @variant_recording.valid?

    ApplicationRecord.transaction do
      @recording.save!
      @variant_recording.save!
    end

    true
  end

  def authorize_product_listing
    head :forbidden unless product_policy.can_index?
  end

  def authorize_product_viewing
    head :forbidden unless product_policy.can_show?(@recording)
  end

  def authorize_product_creation
    head :forbidden unless product_policy.can_create?
  end

  def authorize_product_editing
    head :forbidden unless product_policy.can_edit?(@recording)
  end

  def authorize_product_deletion
    head :forbidden unless product_policy.can_delete?(@recording)
  end

  def product_policy
    ProductPolicy.new(person: Current.person, bucket: Current.bucket)
  end

  def variant_policy
    VariantPolicy.new(person: Current.person, bucket: Current.bucket)
  end
end
