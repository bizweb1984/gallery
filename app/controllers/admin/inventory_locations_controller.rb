class Admin::InventoryLocationsController < AdminController
  before_action :set_navbar
  before_action :find_inventory_location, :only => [:show, :edit, :update, :destroy, :history, :new_inventory, 
    :create_inventory]

  load_and_authorize_resource

  def index
    @inventory_locations = initialize_grid(InventoryLocation)
  end

  def new
    @inventory_location = InventoryLocation.new
    @inventory_location.build_note
  end

  def create
    @inventory_location = InventoryLocation.new(inventory_location_params)
    set_last_inventoried
    changes = @inventory_location.changes.merge(@inventory_location.note.changes)
    respond_to do |format|
      if @inventory_location.save
        inventory_loc_chg = HistoryChange.new
        inventory_loc_chg.new_history(changes, current_user, @inventory_location)
        inventory_loc_chg.save

        format.html { redirect_to edit_admin_inventory_location_path(@inventory_location), notice: 'Inventory Location was successfully created.' }
        format.json { render action: 'show', status: :created, location: @inventory_location }
        format.js   { @success = true }
      else
        flash.now["error"] = @inventory_location.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @inventory_location.errors, status: :unprocessable_entity }
        format.js   {
          @success = false
          @errors = @inventory.errors.full_messages.to_sentence
        }
      end
    end
  end

  def edit
    @inventory_location.build_note if @inventory_location.note.blank?
  end

  def update
    @inventory_location.assign_attributes(inventory_location_params)
    set_last_inventoried
    changes = @inventory_location.changes.merge(@inventory_location.note.changes)
    respond_to do |format|
      if @inventory_location.save
        inventory_loc_chg = HistoryChange.new
        inventory_loc_chg.edit_history(changes, current_user, @inventory_location)
        inventory_loc_chg.save

        format.html { redirect_to edit_admin_inventory_location_path(@inventory_location), notice: 'Inventory Location was successfully updated.' }
        format.json { head :no_content }
      else
        flash.now["error"] = @inventory_location.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @inventory_location.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @inventory_location.destroy
    inventory_loc_chg = HistoryChange.new
    inventory_loc_chg.delete_history(current_user, @inventory_location)
    inventory_loc_chg.save

    respond_to do |format|
      format.html { redirect_to admin_inventory_locations_url }
      format.json { head :no_content }
    end
  end

  def history
    @inventory_location_changes = @inventory_location.history_changes.order("created_at desc").page(params[:page])
  end

  def search
    @inventory_locations = InventoryLocation.search_inventory_location(params[:term])
    list = @inventory_locations.map {|u| Hash[ id: u.id, value: u.name]}
    respond_to do |format|
      format.json { render :json => list}
    end
  end

  private

  def find_inventory_location
    @inventory_location = InventoryLocation.find(params[:id])
  end

  def inventory_location_params
    params.require(:inventory_location).permit(:name, :description, :last_inventoried, :last_inventoried_date, :last_inventoried_time,
     :note_attributes => [:note, :id, "_destroy"])
  end

  def set_last_inventoried
    if inventory_location_params[:last_inventoried_date].present? && inventory_location_params[:last_inventoried_time].present?
      @inventory_location.last_inventoried = DateTime.strptime("#{inventory_location_params[:last_inventoried_date]} #{inventory_location_params[:last_inventoried_time]}", "%m-%d-%Y %I:%M %p")
    end
  end

  def set_navbar
    @menu_inventory_locations = 'active'
  end
end
