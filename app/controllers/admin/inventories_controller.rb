class Admin::InventoriesController < AdminController
  before_action :find_inventory, only: [:undo]

  load_and_authorize_resource

  def index
    @inventories_grid = initialize_grid(Inventory, include: :inventory_location)
  end

  def new
    @inventory = Inventory.new
    @inventory.build_note
    @inventory_location = InventoryLocation.new
    @inventory_location.build_note
  end

  def create
    if inventory_params[:inventoriable_id].present?
      @inventoriable = Work.find(inventory_params[:inventoriable_id])
      @inventory = @inventoriable.inventories.new(inventory_params)
      @inventory.user = current_user
      set_inventory_timestamps
      changes = @inventory.changes.merge(@inventory.note.changes)
      if @inventory.save
        inventory_chg = HistoryChange.new
        inventory_chg.new_inventory(changes, current_user, @inventory)
        inventory_chg.save

        @inventory_history = @inventoriable.inventories
        @last_inventory = @inventory_history.last
        @success = true
      else
        @success = false
        @errors = @inventory.errors.full_messages.to_sentence
      end
    else
      @success = false
      @errors = 'Please enter the correct catalogue number'
    end
  end

  def search_work
    @work = Work.find_by(cr_number: params[:term])
    if @work.present?
      @inventory_history = @work.inventories
      @last_inventory = @inventory_history.last
    end
    respond_to do |format|
      format.js { @success = true }
    end
  end

  def show_work_info
    @work = Work.find(params[:work_id])
    @inventory_history = @work.inventories
  end

  def undo
    @inventory.destroy
    inventory_chg = HistoryChange.new
    inventory_chg.undo_inventory(current_user, @inventory)
    inventory_chg.save
    @work = Work.find(@inventory.inventoriable.id)
    @inventory_history = @work.inventories
  end

  private

  def find_inventory
    @inventory = Inventory.find(params[:id])
  end

  def inventory_params
    params.require(:inventory).permit(:inventory_timestamp, :user_id, :location_id, :inventory_date,
                                      :inventory_time, :inventoriable_id, :inventory_location_id, note_attributes: [:note, :id, '_destroy'])
  end

  def set_inventory_timestamps
    if inventory_params[:inventory_date].present? && inventory_params[:inventory_time].present?
      @inventory.inventory_timestamp = DateTime.strptime("#{inventory_params[:inventory_date]} #{inventory_params[:inventory_time]}", '%m-%d-%Y %I:%M %p')
    end
  end
end
