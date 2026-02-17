class Admin::VenuesController < AdminController
  before_action :find_venue, only: [:edit, :update, :create_photo, :destroy]
  before_action :set_venue_related, only: [:edit]

  def index
    @venues_grid = initialize_grid(
      Venue,
      order:           'venues.venue_name',
      order_direction: 'asc',
      per_page: 40
    )
    set_new_venue
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
  end

  def create
    save_venue_params = HashWithIndifferentAccess.new(venue_params)
    if save_venue_params[:contacts_attributes].present?
      if (save_venue_params[:contacts_attributes]['0']['phone'].present? || save_venue_params[:contacts_attributes]['0']['website'].present?)
        save_venue_params[:contacts_attributes]['0'][:first_name] = save_venue_params[:venue_name]
      else
        save_venue_params.delete(:contacts_attributes)
      end
    end
    venue = Venue.new(save_venue_params)
    changes = venue.changes
    changes.merge!(venue.address.changes) if venue.address.present?
    changes.merge(venue.note.changes) if venue.note.present?
    if venue.save
      venue_chg = HistoryChange.new
      venue_chg.new_venue(changes, current_user, venue)
      venue_chg.save
      if venue.contacts.present?
        venue.contacts.first.delete
        # contact_chg = HistoryChange.new
        # contact_chg.new_contact(changes, current_user, venue.contacts.first)
        # contact_chg.save
      end
      @success = true
    else
      @success = false
    end
  end

  def edit
    @venue.build_note if @venue.note.blank?
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
  end

  def update
    save_venue_params = HashWithIndifferentAccess.new(venue_params)

    if @venue.contacts.first.present? && @venue.contacts.first.persisted?
      @venue.contacts.first.first_name = save_venue_params['venue_name'] if @venue.contacts.first.first_name.blank?
    else
      # if (save_venue_params[:contacts_attributes]['0']['phone'].present? || save_venue_params[:contacts_attributes]['0']['website'].present?)
      #   save_venue_params[:contacts_attributes]['0'][:first_name] = save_venue_params[:venue_name]
      # else
      #   save_venue_params.delete(:contacts_attributes)
      # end
    end

    @venue.assign_attributes(save_venue_params)
    changes = @venue.changes
    changes.merge!(@venue.address.changes) if @venue.address.present?
    changes.merge(@venue.note.changes) if @venue.note.present?

    if @venue.save
      venue_chg = HistoryChange.new
      venue_chg.edit_venue(changes, current_user, @venue)
      venue_chg.save
      if save_venue_params[:contacts_attributes].present? && (save_venue_params[:contacts_attributes]['0'][:phone].present? || save_venue_params[:contacts_attributes]['0'][:website].present?)
        contact_chg = HistoryChange.new
        contact_chg.new_contact(changes, current_user, @venue.contacts.first)
        contact_chg.save
      end
      @success = true
    else
      @success = false
    end

    respond_to do |format|
      format.json { render json: list }
      format.js {}
      format.html { redirect_to edit_admin_venue_path(@venue) }
    end
  end

  def search
    @venues = Venue.includes(:address, :contacts).search_venue(params[:term])
    list = @venues.map do |u|
      Hash[id: u.id, value: u.venue_name, street: u.address.try(:street), city: u.address.try(:city),
           state: u.address.try(:state), postal_code: u.address.try(:postal_code), phone: u.contacts.try(:first).try(:phone), website: u.contacts.try(:first).try(:website),
           contact: u.contacts.try(:first).try(:name_only)]
    end
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def scoped_search
    @venues_grid = initialize_grid(Venue.search_for(params[:scoped_search]))
  end

  def create_photo
    @photo = @venue.photos.build(photo_params)
    respond_to do |format|
      if @photo.save

        venue_chg = HistoryChange.new
        venue_chg.new_photo(current_user, @venue)
        venue_chg.save

        format.html { redirect_to edit_admin_venue_url(@venue), notice: 'Photo was successfully created.' }
      else
        set_venue_related
        @venue_changes = @venue.history_changes.order('created_at desc')
        format.html { render action: 'edit' }
      end
    end
  end

  def delete_photo
    find_venue
    @photo = Photo.find(params[:photoid])
    respond_to do |format|
      if @photo.destroy

        venue_chg = HistoryChange.new
        venue_chg.delete_photo(current_user, @venue, @photo.id)
        venue_chg.save

        format.html { redirect_to edit_admin_venue_url(@venue), notice: 'Photo was successfully deleted.' }
      else
        set_venue_related
        @venue_changes = @venue.history_changes.order('created_at desc')
        format.html { render action: 'edit' }
      end
    end
  end

  def default_photo
    find_venue
    @photo = Photo.find(params[:photoid])
    @venue.default_photo = @photo
    respond_to do |format|
      if @venue.save

        venue_chg = HistoryChange.new
        venue_chg.default_photo(current_user, @venue, @photo.id)
        venue_chg.save

        format.html { redirect_to edit_admin_venue_url(@venue), notice: 'Default Photo selected' }
      else
        set_venue_related
        set_medium_and_media_type
        @venue_changes = @venue.history_changes.order('created_at desc')
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_photo
    find_venue
    @photo = Photo.find(params[:photoid])
    if @photo.is_viewable?
      @photo.is_viewable = false
      locked = 'locked'
    else
      @photo.is_viewable = true
      locked = 'unlocked'
    end
    respond_to do |format|
      if @photo.save

        venue_chg = HistoryChange.new
        venue_chg.lock_photo(current_user, @venue, locked, @photo.id)
        venue_chg.save

        format.html { redirect_to edit_admin_venue_url(@venue), notice: "Photo was successfully #{locked}." }
      else
        set_venue_related
        set_medium_and_media_type
        @venue_changes = @venue.history_changes.order('created_at desc')
        format.html { render action: 'edit' }
      end
    end
  end

  def zoom_photo
    find_venue
    @photo = Photo.find(params[:photoid])
    if @photo.is_zoom_on?
      @photo.is_zoom_on = false
      zoom = 'off'
    else
      @photo.is_zoom_on = true
      zoom = 'on'
    end
    respond_to do |format|
      if @photo.save

        venue_chg = HistoryChange.new
        venue_chg.zoom_photo(current_user, @venue, zoom, @photo.id)
        venue_chg.save

        format.html { redirect_to edit_admin_venue_url(@venue), notice: "Zoom functionality was turned #{zoom}." }
      else
        set_venue_related
        set_medium_and_media_type
        @venue_changes = @venue.history_changes.order('created_at desc')
        format.html { render action: 'edit' }
      end
    end
  end

  def destroy
    if @venue.clear_to_delete?
      @venue.destroy

      venue_chg = HistoryChange.new
      venue_chg.delete_venue(current_user, @venue)
      venue_chg.save

      respond_to do |format|
        format.html { redirect_to admin_venues_url }
        format.json { head :no_content }
      end
    else
      flash[:error] = 'We are sorry, but cannot delete this venue.'
      redirect_to admin_venues_url
    end
  end

  private

  def venue_params
    # params.require(:venue)
    #       .permit(:venue_name, :parent_id, :is_public_collection, :is_closed,
    #               address_attributes: [:street, :street2, :city, :state,
    #                                    :postal_code, :country, :id, '_destroy'],
    #               contacts_attributes: [:honorific, :first_name, :last_name,
    #                                     :title, :company, :phone, :fax, :website,
    #                                     :email, :id, '_destroy'],
    #               note_attributes: [:note, :id, '_destroy'])
    params.require(:venue)
          .permit(:venue_name, :parent_id, :is_public_collection, :is_closed, :phone, :website,
                  address_attributes: [:street, :street2, :city, :state,
                                       :postal_code, :country, :id, '_destroy'],
                  contacts_attributes: [:honorific, :first_name, :last_name,
                                        :title, :company, :phone, :fax, :website,
                                        :email, :id, '_destroy'],
                  note_attributes: [:note, :id, '_destroy'])

  end

  def photo_params
    params.require(:photo).permit(:photo) if params[:photo]
  end

  def find_venue
    @venue = Venue.includes(:photos, :provenances, :exhibitions, :original)
                  .references(:photos, :provenances, :exhibitions, :original)
                  .find(params[:id])
    @original_venue = @venue.original if @venue.original.present?
  end

  def set_venue_related
    @photos = @venue.photos
    @venue.address.present? ? @venue.address : @venue.build_address
    @contact_build = @venue.contacts.present? ? @venue.contacts.first : @venue.contacts.build

    @contacts = @venue.contacts
    @contact = Contact.new
    @exhibitions = @venue.exhibitions.order(opening_date: :asc)
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
    @owns_currently_provenances = @venue.owns_currently_provenances
    @ex_owner_provenances = @venue.ex_owner_provenances
  end

  def set_new_venue
    @venue = Venue.new
    @venue.build_address
    @venue.build_note
    @contact = @venue.contacts.build
  end
end
