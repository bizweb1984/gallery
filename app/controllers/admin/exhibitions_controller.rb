class Admin::ExhibitionsController < AdminController
  before_action :find_exhibition, only: [
    :show, :edit, :update, :destroy, :create_photo, :delete_photo,
    :lock_photo, :sort_photos, :history, :create_attachment,
    :delete_attachment, :lock_attachment, :edit_note, :save_exhibition_title,:lock_photo_all,
    :resort, :remove_parent_exhibition
  ]
  before_action :get_installation_photos_and_works, only: [
    :edit, :update, :create_photo, :add_selected_works,
    :delete_selected_works, :sort_photos, :create_attachment,:lock_photo_all,
    :delete_attachment, :lock_attachment
  ]
  before_action :set_venue, only: [:new, :create, :edit, :update, :create_photo]
  before_action :set_navbar

  load_and_authorize_resource
  skip_load_resource only: :update_note

  def index

    if params[:search].present?
      session[:admin_exhibition_per] = params[:search][:per] if params[:search][:per].present?
    else
      session[:admin_exhibition_per] = 20 unless session[:admin_exhibition_per].present?
    end

    @per = session[:admin_exhibition_per]
    @per = ALL_WORKS_PER_PAGE if @per == 'all'

    if params[:search]
      if params[:search][:exhibition_title].present?
        @exhibition_title = params[:search][:exhibition_title].gsub('+', ' ')
        params[:search][:exhibition_title] = @exhibition_title
      end

      @exhibitions = Exhibition.advanced_search(params[:search], params[:order], params[:direction])
                               .page(params[:page]).per(@per)
      # if params[:search][:save_search]
      #   SavedSearch.save_advanced_search(params[:search], 'exhibitions')
      # end

      if params[:save_recordset]
        search = Exhibition.where(id: params[:search][:ids])

        if params[:search][:ids]
          if params[:search][:set_id].present?
            SavedSearch.update_recordset(params[:search])
            redirect_to(admin_exhibitions_path(search: SavedSearch.find(params[:search][:set_id]).saved_search)) && return
          else
            if SavedSearch.exhibition_recordsets.find_by_title(params[:search][:set_title].tr('+', ' ')).present?
              flash[:error] = 'Recordset name already taken'
              params[:search].delete(:set_title)
              @exhibitions = search.page(params[:page]).per(@per)
            else
              @exhibitions = search.page(params[:page]).per(@per)
              SavedSearch.create(saved_search: params[:search].to_hash, saved_search_type: 'exhibition_recordsets', title: params[:search][:set_title])
            end
          end
        elsif params[:search][:set_id]
          flash[:error] = 'Recordset name already taken'
          flash[:error] = 'Please select at least one record from list to append' unless SavedSearch.update_recordset(params[:search])

          redirect_to(admin_exhibitions_path) && return
        else
          flash[:error] = 'Please select at least one record from list to add recordset'
          params[:search].delete(:set_title)

          redirect_to(admin_exhibitions_path) && return
        end
      else
        search = Exhibition.advanced_search(params[:search], params[:order], params[:direction])
        @exhibitions = search.page(params[:page]).per(@per)
        if params[:search][:save_search]
          SavedSearch.save_advanced_search(params[:search], 'exhibitions')
        end
      end

      @venue = params[:search][:venue] if params[:search][:venue].present?
      @year = params[:search][:year] if params[:search][:year].present?
    else
      exhibitions = Exhibition.includes(:venue).references(:venue)
      if params[:order].present? && params[:direction].present?
        exhibitions = exhibitions.order("#{params[:order]} #{params[:direction]}")
      else
        exhibitions = exhibitions.order('exhibitions.opening_date asc')
      end
      @exhibitions = exhibitions.page(params[:page])
    end
    @saved_searches = SavedSearch.exhibitions
    @saved_recordsets = SavedSearch.exhibition_recordsets
  end

  def show; end

  def new
    @exhibition = Exhibition.new
    @exhibition.build_note
    @exhibition.build_excerpt
    @venue = @exhibition.build_venue
    @venue.build_address
    @contact = @venue.contacts.build
  end

  def create
    @exhibition = Exhibition.new(exhibition_params)
    set_date_object
    changes = @exhibition.changes
    changes.merge!(@exhibition.note.changes) if @exhibition.note.present?
    changes.merge!(@exhibition.excerpt.changes) if @exhibition.excerpt.present?
    respond_to do |format|
      if @exhibition.save
        exh_chg = HistoryChange.new
        exh_chg.new_history(changes, current_user, @exhibition)
        exh_chg.save

        format.html { redirect_to edit_admin_exhibition_path(@exhibition), notice: 'Exhibition was successfully created.' }
        format.json { render action: 'show', status: :created, location: @exhibition }
      else
        flash.now['error'] = @exhibition.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @exhibition.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
    @exhibition.build_note if @exhibition.note.blank?
    @photo = @exhibition.photos.build
    @attachments = @exhibition.attachments
    @attachment = @exhibition.attachments.build
  end

  def update
    @exhibition.assign_attributes(exhibition_params)
    set_date_object
    changes = @exhibition.changes
    changes.merge!(@exhibition.note.changes) if @exhibition.note.present?
    changes.merge!(@exhibition.excerpt.changes) if @exhibition.excerpt.present?
    respond_to do |format|
      if @exhibition.save
        exh_chg = HistoryChange.new
        exh_chg.edit_history(changes, current_user, @exhibition)
        exh_chg.save

        format.html { redirect_to edit_admin_exhibition_path(@exhibition), notice: 'Exhibition was successfully updated.' }
        format.json { head :no_content }
      else
        @photo = @exhibition.photos.build
        @attachments = @exhibition.attachments
        @attachment = @exhibition.attachments.build
        flash.now['error'] = @exhibition.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @exhibition.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @exhibition.destroy
    exh_chg = HistoryChange.new
    exh_chg.delete_history(current_user, @exhibition)
    exh_chg.save

    respond_to do |format|
      format.html { redirect_to admin_exhibitions_url }
      format.json { head :no_content }
    end
  end

  def search_venue
    @venues = Venue.search_venue(params[:term])
    list = @venues.map do |u|
      Hash[id: u.id, value: u.venue_name, street: u.address.street, city: u.address.city,
           state: u.address.state, postal_code: u.address.postal_code, phone: u.contact.phone, website: u.contact.website,
           contact: u.contact.name_only]
    end
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def create_photo
    @photo = @exhibition.photos.build(photo_params)
    respond_to do |format|
      if @photo.save
        if params[:cover_image].present?
          check_cover_image
        else
          exh_chg = HistoryChange.new
          exh_chg.new_photo(current_user, @exhibition)
          exh_chg.save
        end
        format.html do
          redirect_to edit_admin_exhibition_url(@exhibition),
                      notice: "#{params[:cover_image].present? ? 'Cover image' : 'Photo'} was successfully created."
        end
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def delete_photo
    @photo = @exhibition.photos.find(params[:photo_id])
    @photo.remove_from_list
    respond_to do |format|
      if @photo.destroy
        exh_chg = HistoryChange.new
        exh_chg.delete_photo(current_user, @exhibition, @photo.id)
        exh_chg.save

        format.html { redirect_to edit_admin_exhibition_url(@exhibition), notice: 'Photo was successfully deleted.' }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_photo
    @photo = @exhibition.photos.find(params[:photo_id])
    @photo.is_viewable = if @photo.is_viewable?
                           false
                         else
                           true
                         end
    respond_to do |format|
      if @photo.save
        exh_chg = HistoryChange.new
        exh_chg.lock_photo(current_user, @exhibition, (@photo.is_viewable? ? 'unlocked' : 'locked').to_s, @photo.id)
        exh_chg.save

        format.html { redirect_to edit_admin_exhibition_url(@exhibition), notice: "Photo was successfully #{@photo.is_viewable? ? 'unlocked' : 'locked'}." }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_photo_all
    @installation_photos.update_all(is_viewable: true)
    respond_to do |format|
      format.html { render :js => "window.location.reload()" }
    end
  end

  def sort_photos
    params[:photo].each_with_index do |id, index|
      @installation_photos.where(id: id).update_all(position: index + 1)
    end
    exh_chg = HistoryChange.new
    exh_chg.sort_photos(current_user, @exhibition)
    exh_chg.save
    render nothing: true
  end

  def history
    @exhibition_changes = @exhibition.history_changes.order('created_at desc').page(params[:page])
  end

  def scoped_search
    @exhibitions = Exhibition.search_exhibition(params[:scoped_search])
  end

  def search
    @exhibitions = Exhibition.search_exhibition(params[:term]).not_previous_exhibition
    list = @exhibitions.map { |u| {
      id: u.id,
      value: "##{u.id} - #{u.exhibition_title} - #{u.venue.venue_name} - #{u.opening_date.to_formatted_s(:date_only_slashed)}"} }
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def delete_attachment
    @attachment = Attachment.find(params[:attachmentid])
    respond_to do |format|
      if @attachment.destroy

        wc = HistoryChange.new
        wc.delete_attachment(current_user, @exhibition, @attachment.id)
        wc.save

        format.html do
          redirect_to edit_admin_exhibition_url(@exhibition),
                      notice: 'Attachment was successfully deleted.'
        end
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_attachment
    @attachment = Attachment.find(params[:attachmentid])
    if @attachment.is_viewable?
      @attachment.is_viewable = false
      locked = 'locked'
    else
      @attachment.is_viewable = true
      locked = 'unlocked'
    end
    respond_to do |format|
      if @attachment.save

        wc = HistoryChange.new
        wc.lock_attachment(current_user, @exhibition, locked, @attachment.id)
        wc.save

        format.html { redirect_to edit_admin_exhibition_url(@exhibition), notice: "Attachment was successfully #{locked}." }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def create_attachment
    @attachment = @exhibition.attachments.build(attachment_params)
    respond_to do |format|
      if @attachment.save

        wc = HistoryChange.new
        wc.new_attachment(current_user, @exhibition)
        wc.save

        format.html { redirect_to edit_admin_exhibition_url(@exhibition), notice: 'Document was successfully created.' }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def edit_note
    @exhibition_work = @exhibition.exhibition_works.where(work_id: params[:work_id]).first
    @exhibition_work.build_note if @exhibition_work.note.nil?
  end

  def update_note
    @exhibition_work = ExhibitionWork.find(params[:id])
    @exhibition_work.assign_attributes(exhibition_work_params)
    changes = @exhibition_work.changes.merge(@exhibition_work.note.changes)
    if @exhibition_work.save
      exhibition_work_chg = HistoryChange.new
      exhibition_work_chg.edit_associated_work_note(changes, current_user, @exhibition_work.work, @exhibition_work.exhibition)
      exhibition_work_chg.save

      @success = true
    else
      @success = false
    end
  end

  def title_edit
    if params[:exhibition_title]
      @exhibition_title = params[:exhibition_title]
      @exhibitions = Exhibition.where('exhibition_title LIKE ?', "%#{@exhibition_title}%")
                               .joins(:venue)
                               .order('exhibitions.opening_date asc')
                               .page(params[:page]).per(params[:limit])
    else
      @exhibitions = Exhibition.joins(:venue)
                               .order('exhibitions.opening_date asc')
                               .page(params[:page]).per(params[:limit])
    end
  end

  def save_exhibition_title
    @exhibition.update_attributes(exhibition_title: params[:value])
    render nothing: true, status: 204
  end

  def resort
    @exhibition.resort_works
    redirect_to edit_admin_exhibition_url(@exhibition), notice: 'Works was successfully resorted.'
  end

  def remove_parent_exhibition
    @exhibition.update!(parent_id: nil)
    redirect_to action: :edit, id: @exhibition.id
  end

  private

  def find_exhibition
    @exhibition = Exhibition.find(params[:id])
  end

  def get_installation_photos_and_works
    if @exhibition.cover_image.present?
      @installation_photos = @exhibition.photos.where.not('photos.id = ?', @exhibition.cover_image_id)
    else
      @installation_photos = @exhibition.photos.where.not(id: nil)
    end
    @exhibition_works = @exhibition.works.order_by_parameter("cr_number_desc")
  end

  def exhibition_params
    params.require(:exhibition).permit(:exhibition_title, :group_show, :venue_id, :parent_id, :opening_date,
                                       :closing_date, :is_exhibition_work, :exhibition_date_string, :is_hidden, { work_ids: [] },
                                       note_attributes: [:note, :id, '_destroy'], excerpt_attributes: [:excerpt, :id, '_destroy'])
  end

  def exhibition_work_params
    params.require(:exhibition_work).permit(note_attributes: [:note, :id, '_destroy']) if params[:exhibition_work]
  end

  def set_date_object
    if exhibition_params[:opening_date].present?
      @exhibition.opening_date = Date.strptime(exhibition_params[:opening_date], '%m-%d-%Y')
    end
    if exhibition_params[:closing_date].present?
      @exhibition.closing_date = Date.strptime(exhibition_params[:closing_date], '%m-%d-%Y')
    end
  end

  def set_venue
    @venue = Venue.new
    @venue.build_address
    @contact = @venue.contacts.build
    @original_venues = Venue.original_venues
  end

  def photo_params
    params.require(:photo).permit(:photo) if params[:photo]
  end

  def check_cover_image
    @exhibition.cover_image.destroy if @exhibition.cover_image.present?
    @exhibition.cover_image = @photo
    @exhibition.save!
    @photo.set_list_position(0)
    exh_chg = HistoryChange.new
    exh_chg.new_cover_image(current_user, @exhibition, @photo.id)
    exh_chg.save
  end

  def set_navbar
    @menu_exhibitions = 'active'
  end

  def attachment_params
    if params[:attachment]
      params.require(:attachment).permit(:file_name, :attachment_type, :file_number)
    else
      {}
    end
  end
end
