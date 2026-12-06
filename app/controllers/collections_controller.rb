class CollectionsController < ApplicationController
  layout "collections"
  load_and_authorize_resource
  around_action :set_time_zone, only: [ :show ]

  def index
    @collections = Collection.roots
  end

  def show
  end

  def new
    @collection = Collection.new
  end

  def new_subcollection
    @subcollection = Collection.new parent_id: @collection.id
  end

  def create
    if @collection.save
      notice = @collection.parent.present? ? "Subcollection was successfully created." : "Collection was successfully created."
      redirect_to @collection, notice: notice
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    @collection.assign_attributes(collection_params)
    authorize_new_parent if @collection.ancestry_changed?
    if @collection.save
      redirect_to @collection, notice: "#{@collection.collection_name} was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    parent = @collection.parent
    @collection.destroy!
    redirect_to parent || collections_path, status: :see_other, notice: "#{@collection.collection_name} was successfully deleted."
  end

  private

    # Moving a collection needs permission to manage where it's going; only
    # site admins can make it a root collection.
    def authorize_new_parent
      authorize! :manage, @collection.parent || Collection.new
    end

    def collection_params
      ps = params.require(:collection).permit(
        :title, :short_title, :description, :content, :parent_id, :subcollection_name,
        :time_zone, :order, :theme_color,
        :icon, :banner, :remove_icon, :remove_banner, :admin_emails
      )
      ps[:theme_color] = nil if params[:collection][:set_theme_color] == "0"
      ps
    end

    def set_time_zone(&block)
      Time.use_zone(@collection.inherited_time_zone, &block)
    end
end
