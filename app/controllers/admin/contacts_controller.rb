class Admin::ContactsController < AdminController
  before_action :find_contact, only: [
    :show, :edit, :update, :destroy, :destroy_from_venue,
    :history, :delete_venue, :add_venue
  ]
  before_action :get_related, only: [:edit, :update]
  before_action :set_navbar

  load_and_authorize_resource

  def index
    process_order_cookies
    @contacts_grid = initialize_grid(Contact.advanced_search(params[:grid], cookies[:contact]))
    if params[:grid] && params[:grid][:save_search]
      SavedSearch.save_advanced_search(params[:grid], 'contacts')
    end
    @saved_searches = SavedSearch.contacts
  end

  def show; end

  def new
    @contact = Contact.new
    @contact.build_address
    @contact.build_note
  end

  def create
    @contact = Contact.new(contact_params)
    changes = @contact.changes
    changes.merge!(@contact.address.changes) if @contact.address.present?
    changes.merge!(@contact.note.changes) if @contact.note.present?
    respond_to do |format|
      if @contact.save
        contact_chg = HistoryChange.new
        contact_chg.new_contact(changes, current_user, @contact)
        contact_chg.save

        format.html { redirect_to edit_admin_contact_path(@contact), notice: 'Contact was successfully created.' }
        format.json { render action: 'show', status: :created, location: @contact }
      else
        flash.now['error'] = @contact.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @contact.errors, status: :unprocessable_entity }
      end
    end
  end

  def create_contact
    contact = Contact.new(contact_params)
    @success = if contact.save
                 true
               else
                 false
               end
  end

  def edit
    @contact.address.present? ? @contact.address : @contact.build_address
    @contact.note.present? ? @contact.note : @contact.build_note
  end

  def update
    @contact.assign_attributes(contact_params)
    changes = @contact.changes
    changes.merge!(@contact.address.changes) if @contact.address.present?
    changes.merge!(@contact.note.changes) if @contact.note.present?
    respond_to do |format|
      if @contact.save

        contact_chg = HistoryChange.new
        contact_chg.edit_contact(changes, current_user, @contact)
        contact_chg.save

        format.html { redirect_to edit_admin_contact_path(@contact), notice: 'Contact was successfully updated.' }
        format.json { head :no_content }
      else
        flash.now['error'] = @contact.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @contact.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @contact.destroy

    contact_chg = HistoryChange.new
    contact_chg.delete_contact(current_user, @contact)
    contact_chg.save

    respond_to do |format|
      format.html { redirect_to admin_contacts_url }
      format.json { head :no_content }
    end
  end

  def destroy_from_venue
    @venue = Venue.find(params[:venue_id])
    @venue.contacts.delete(@contact)
    @contacts_size = @venue.contacts.reload.count
    respond_to do |format|
      format.js { render :js => "window.location.reload()" }
    end
  end

  def create_from_venue
    if contact_params_from_venue[:contact_id].present?
      @contact = Contact.find(contact_params_from_venue[:contact_id])
    else
      @contact = Contact.new_for_venue(contact_params_from_venue)
    end
    if @contact.save
      @venue = Venue.find(contact_params_from_venue[:venue_id])
      @contact.venues << @venue
      @contacts_size = @venue.contacts.reload.count
      changes = @contact.changes
      contact_chg = HistoryChange.new
      contact_chg.new_contact(changes, current_user, @contact)
      contact_chg.save
    end

    respond_to do |format|
      format.js { render '/admin/venues/create_from_venue' }
    end
  end

  def search
    @contacts = Contact.search_contact(params[:term])
    list = @contacts.map { |u| Hash[id: u.id, value: u.name_only] }
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def history
    @contact_changes = @contact.history_changes.order('created_at desc').page(params[:page])
  end

  def scoped_search
    @contacts_grid = initialize_grid(Contact.search_for(params[:scoped_search]))
  end

  def search_contact_type
    @contact_types = ContactType.search_contact_type(params[:term])
    list = @contact_types.map { |u| Hash[id: u.id, value: u.contact_type] }
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def delete_venue
    @venue = Venue.find(params[:venue_id])
    @contact.venues.delete(params[:venue_id])
    @venues_size = @contact.venues.reload.count
  end

  def add_venue
    @venue = Venue.find(params[:associated_venue_id])
    @contact.venues << @venue
    @venues_size = @contact.venues.count
  end

  private

  def contact_params
    params.require(:contact).permit(:honorific, :first_name, :last_name, :title, :company, :phone, :fax, :website,
                                    :email, :contact_type_id, address_attributes: [:street, :street2, :city, :state, :postal_code, :country, :id, '_destroy'], note_attributes: [:note, :id])
  end

  def contact_params_from_venue
    params.permit(:venue_id, :contact_id, :search_contact,
                  contact: [
                    :honorific, :first_name, :last_name, :title, :company,
                    :phone, :fax, :website, :email
                  ])
  end

  def find_contact
    @contact = Contact.find(params[:id])
  end

  def get_related
    @bibliographies = @contact.bibliographies | @contact.venue_bibliographies | @contact.publisher_bibliographies
    @owns_currently_provenances = @contact.owns_currently_provenances
    @ex_owner_provenances = @contact.ex_owner_provenances
    @archival_photos = @contact.archival_photos
    @venues = @contact.venues
    @venue = Venue.new
  end

  def set_navbar
    @menu_owners = 'active'
  end

  def process_order_cookies
    if params[:grid] && params[:grid][:order]
      cookies[:contact] = "#{params[:grid][:order]} #{params[:grid][:order_direction]}"
    end
  end
end
