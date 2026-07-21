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
  end

  def new
    @product = Product.new
  end

  def create
    @recording = recordings.build(recordable: Product.new(product_params))

    if @recording.save
      redirect_to admin_product_path(@recording), notice: "Product was successfully created."
    else
      @product = @recording.recordable
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @product = @recording.recordable
  end

  def update
    @recording.recordable = Product.new(product_params)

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
    params.require(:product).permit(:title, :body)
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
end
