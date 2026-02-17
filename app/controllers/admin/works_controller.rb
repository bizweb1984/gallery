class Admin::WorksController < AdminController
  before_action :set_work, only: [
    :show, :edit, :destroy, :create_photo, :create_provenance,
    :create_exhibition, :create_bibliography, :create_attachment, :new_proverlay, :create_archival_photo,
    :sort_provenances, :sort_photos
  ]
  before_action :find_contacts, only: [
    :show, :edit, :update, :destroy, :create_photo, :create_provenance,
    :create_exhibition, :create_bibliography, :create_attachment, :new_proverlay, :create_archival_photo
  ]
  before_action :set_medium_and_media_type, only: [:new, :edit]
  before_action :find_associated_object, only: [:search, :add_selected_works, :delete_selected_works, :sort_works]
  before_action :get_associated_works, only: [:add_selected_works, :delete_selected_works]
  before_action :thumbnail_or_list
  before_action :set_navbar

  load_and_authorize_resource

  # GET /admin/works
  # GET /admin/works.json
  def index
    @list_view = if @list
                   'listing_view'
                 else
                   'thumbnail_view'
                 end
    if params[:q].present?
      session[:admin_works_per] = params[:q][:per] if params[:q][:per].present?
    else
      session[:admin_works_per] = 20 unless session[:admin_works_per].present?
    end

    @per = session[:admin_works_per]
    @order = session[:admin_works_order].present? ? session[:admin_works_order] : 'date'
    @per = ALL_WORKS_PER_PAGE if @per == 'all'

    if params[:q]
      @title = params[:q][:title] ? params[:q][:title] : ''
      @cr_number = params[:q][:cr_number] ? params[:q][:cr_number] : ''
      @year = params[:q][:year] ? params[:q][:year] : ''
      @media_type = params[:q][:media_type] ? params[:q][:media_type] : ''
      @medium_type = params[:q][:medium_type] ? params[:q][:medium_type] : ''
      @measurement = params[:q][:measurement] ? params[:q][:measurement] : ''
      @works = Work.filter(params[:q], @order, params[:direction]).page(params[:page]).per(@per)
    elsif params[:search]
      @title = params[:search][:title] ? params[:search][:title] : ''
      @cr_number = params[:search][:cr_number] ? params[:search][:cr_number] : ''
      @location = params[:search][:location] ? params[:search][:location] : ''
      @year = params[:search][:year] ? params[:search][:year] : ''
      @media_type = params[:search][:media_type] ? params[:search][:media_type] : ''
      @medium_type = params[:search][:medium_type] ? params[:search][:medium_type] : ''
      @status = params[:search][:status] ? params[:search][:status] : ''
      @continue = params[:search][:continue] ? params[:search][:continue] : ''
      @framed = params[:search][:framed] ? params[:search][:framed] : ''
      @measurement = params[:search][:measurement] ? params[:search][:measurement] : ''
      if params[:save_search_selected_works]
        if params[:search][:ids]
          search = Work.where(id: params[:search][:ids])
          @works = search.page(params[:page]).per(@per)
          SavedSearch.create(saved_search: params[:search].to_hash, saved_search_type: 'works', title: params[:search][:search_title])
        else
          @works = Work.page(params[:page]).per(@per).all
        end
      elsif params[:save_recordset]
        search = Work.where(id: params[:search][:ids])

        if params[:search][:ids]
          if params[:search][:set_id].present?
            SavedSearch.update_recordset(params[:search])
            redirect_to(admin_works_path(search: SavedSearch.find(params[:search][:set_id]).saved_search)) && return
          else
            if SavedSearch.work_recordsets.find_by_title(params[:search][:set_title].tr('+', ' ')).present?
              flash[:error] = 'Recordset name already taken'
              params[:search].delete(:set_title)
              @works = search.page(params[:page]).per(@per)
            else
              @works = search.page(params[:page]).per(@per)
              SavedSearch.create(saved_search: params[:search].to_hash, saved_search_type: 'work_recordsets', title: params[:search][:set_title])
            end
          end
        elsif params[:search][:set_id]
          flash[:error] = 'Recordset name already taken'
          flash[:error] = 'Please select at least one record from list to append' unless SavedSearch.update_recordset(params[:search])

          redirect_to(admin_works_path) && return
        else
          flash[:error] = 'Please select at least one record from list to add recordset'
          params[:search].delete(:set_title)

          redirect_to(admin_works_path) && return
        end
      else
        search = Work.advanced_search(params[:search], @order, params[:direction])
        @works = search.page(params[:page]).per(@per)
        if params[:search][:save_search]
          SavedSearch.save_advanced_search(params[:search], 'works')
        end
      end
    else
      if @order.present?
        @works = Work.page(params[:page]).per(@per).order_by_parameter(@order, params[:direction]).all
      else
        @works = Work.page(params[:page]).per(@per).all
      end
    end
    @saved_searches = SavedSearch.works
    @saved_recordsets = SavedSearch.work_recordsets
    @excel_generator = ExcelGenerator.last_generator(@saved_recordsets.first.id)
    respond_to do |format|
      format.html
      format.js
    end
  end

  # GET /admin/works/1
  # GET /admin/works/1.json
  def show
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: 'file_name',
               layout: 'pdf.pdf'
      end
    end
  end

  # GET /admin/works/new
  def new
    @work = Work.new
    @work.build_note
  end

  # GET /admin/works/1/edit
  def edit
    @work.build_note unless @work.note.present?
    get_history_changes
  end

  # POST /admin/works
  # POST /admin/works.json
  def create
    @work = Work.new(work_params)
    if work_params[:last_known_date].present?
      @work.last_known_date = Date.strptime(work_params[:last_known_date], '%m-%d-%Y')
    end
    if work_params[:gift_or_sale].present?
      # @work.gift_or_sale = Date.strptime(work_params[:gift_or_sale], '%m-%d-%Y')
    end
    changes = @work.changes.merge(@work.note.changes)

    respond_to do |format|
      if @work.save

        wc = HistoryChange.new
        wc.new_history(changes, current_user, @work)
        wc.save

        format.html { redirect_to edit_admin_work_path(@work), notice: 'Work was successfully created.' }
        format.json { render action: 'show', status: :created, location: @work }
      else
        set_medium_and_media_type
        flash.now['error'] = @work.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @work.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /admin/works/1
  # PATCH/PUT /admin/works/1.json
  def update
    find_work
    @work.assign_attributes(work_params)
    if work_params[:last_known_date].present?
      @work.last_known_date = Date.strptime(work_params[:last_known_date], '%m-%d-%Y')
    end
    if work_params[:gift_or_sale].present?
      # @work.gift_or_sale = Date.strptime(work_params[:gift_or_sale], '%m-%d-%Y')
    end
    changes = @work.changes.merge(@work.note.changes)
    cr_number_change = @work.cr_number_changed?

    respond_to do |format|
      if @work.save
        update_photos_and_attachments if cr_number_change
        wc = HistoryChange.new
        wc.edit_history(changes, current_user, @work)
        wc.save

        format.html { redirect_to edit_admin_work_path(@work), notice: 'Work was successfully updated.' }
        format.json { head :no_content }
      else

        set_work_related
        set_medium_and_media_type
        get_history_changes
        flash.now['error'] = @work.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @work.errors, status: :unprocessable_entity }
      end
    end
  end

  def create_pdfs
    @works = Work.select('id, title')
  end

  def pdfs
    @works = if params[:ids]
               Work.where(id: params[:ids]).includes(:photos, :provenances, :exhibitions, :note).all
             else
               Work.includes(:photos, :provenances, :exhibitions, :bibliographies).all
             end
    respond_to do |format|
      format.pdf do
        render pdf: 'file_name',
               layout: 'pdf_no_header.pdf'
      end
    end
  end

  # DELETE /admin/works/1
  # DELETE /admin/works/1.json
  def destroy
    @work.destroy

    wc = HistoryChange.new
    wc.delete_history(current_user, @work)
    wc.save

    respond_to do |format|
      format.html { redirect_to admin_works_url }
      format.json { head :no_content }
    end
  end

  def history
    find_work
    get_history_changes
  end

  def new_proverlay
    @provernance = @work.provenances.build
  end

  def create_photo
    @photo = @work.photos.build(photo_params)
    respond_to do |format|
      if @photo.save

        wc = HistoryChange.new
        wc.new_photo(current_user, @work)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: 'Photo was successfully created.' }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def delete_photo
    find_work
    @photo = Photo.find(params[:photoid])
    respond_to do |format|
      if @photo.destroy

        wc = HistoryChange.new
        wc.delete_photo(current_user, @work, @photo.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: 'Photo was successfully deleted.' }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_photo
    find_work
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

        wc = HistoryChange.new
        wc.lock_photo(current_user, @work, locked, @photo.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: "Photo was successfully #{locked}." }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def zoom_photo
    find_work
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

        wc = HistoryChange.new
        wc.zoom_photo(current_user, @work, zoom, @photo.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: "Zoom functionality was turned #{zoom}." }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def delete_attachment
    find_work
    @attachment = Attachment.find(params[:attachmentid])
    respond_to do |format|
      if @attachment.destroy

        wc = HistoryChange.new
        wc.delete_attachment(current_user, @work, @attachment.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: 'Attachment was successfully deleted.' }
      else

        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def lock_attachment
    find_work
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
        wc.lock_attachment(current_user, @work, locked, @attachment.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: "Attachment was successfully #{locked}." }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def create_attachment
    @attachment = @work.attachments.build(attachment_params)
    respond_to do |format|
      if @attachment.save

        wc = HistoryChange.new
        wc.new_attachment(current_user, @work)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: 'Document was successfully created.' }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def default_photo
    find_work
    @photos = @work.photos.rank(:thumb_position)
    @photos.each{ |photo|photo.is_default = false; photo.save }
    @photo = Photo.find(params[:photoid])
    @photo.is_default = true
    @photo.save
    @work.default_photo = @photo
    respond_to do |format|
      if @work.save(validate: false)

        wc = HistoryChange.new
        wc.default_photo(current_user, @work, @photo.id)
        wc.save

        format.html { redirect_to edit_admin_work_url(@work), notice: 'Default Photo selected' }
      else
        set_work_related
        set_medium_and_media_type
        get_history_changes
        format.html { render action: 'edit' }
      end
    end
  end

  def new_provenance
    find_work
    @provenance = @work.provenances.build
    render 'new_provenance', layout: false
  end

  def create_provenance
    @provenance = @work.provenances.build(provenance_params)
    if provenance_params[:date_acquired].present?
      date_acquired = provenance_params[:date_acquired].include?('/') ? provenance_params[:date_acquired] : "01/01/#{provenance_params[:date_acquired]}"
      @provenance.date_acquired = Date.strptime(date_acquired, '%m/%d/%Y') unless date_acquired.include?('_')
    end
    if provenance_params[:date_transfered].present?
      date_transfered = provenance_params[:date_transfered].include?('/') ? provenance_params[:date_transfered] : "01/01/#{provenance_params[:date_transfered]}"
      @provenance.date_transfered = Date.strptime(date_transfered, '%m/%d/%Y') unless date_transfered.include?('_')
    end
    changes = @provenance.changes
    if @provenance.save

      wc = HistoryChange.new
      wc.new_provenance(changes, current_user, @work)
      wc.save

      @success = true
    else
      @success = false
      @errors = @provenance.errors.full_messages.to_sentence
    end
  end

  def edit_provenance
    find_work
    @provenance = @work.provenances.find(params[:provenanceid])
    @provenance_attachments = @provenance.attachments
    @new_provenance_attachment = Attachment.new
    render 'edit_provenance', layout: false
  end

  def upload_provenance_attachment
    @provenance = Provenance.find(provenance_attachment_params[:attachable_id])
    @attachment = @provenance.attachments.create(provenance_attachment_params)
    respond_to do |format|
      format.js
    end
  end

  def lock_provenance_attachment
    @attachment = Attachment.find(params[:id])
    @attachment.is_viewable = if @attachment.is_viewable
                                false
                              else
                                true
                              end
    @attachment.save
  end

  def delete_provenance_attachment
    @attachment = Attachment.find(params[:id])
    @attachment.destroy

    respond_to do |format|
      format.js
    end
  end

  def update_provenance
    find_work
    @provenance = @work.provenances.find(params[:provenanceid])
    @provenance.assign_attributes(provenance_params)
    if provenance_params[:date_acquired].present?
      date_acquired = provenance_params[:date_acquired].include?('/') ? provenance_params[:date_acquired] : "01/01/#{provenance_params[:date_acquired]}"
      @provenance.date_acquired = Date.strptime(date_acquired, '%m/%d/%Y') unless date_acquired.include?('_')
    end
    if provenance_params[:date_transfered].present?
      date_transfered = provenance_params[:date_transfered].include?('/') ? provenance_params[:date_transfered] : "01/01/#{provenance_params[:date_transfered]}"
      @provenance.date_transfered = Date.strptime(date_transfered, '%m/%d/%Y') unless date_transfered.include?('_')
    end
    changes = @provenance.changes
    if @provenance.save
      wc = HistoryChange.new
      wc.edit_provenance(changes, current_user, @work, @provenance.id)
      wc.save

      @success = true
    else
      @success = false
      @errors = @provenance.errors.full_messages.to_sentence
    end
  end

  def delete_provenance
    find_work
    @provenance = @work.provenances.find(params[:provenanceid])
    if @provenance.destroy
      @provenances_size = @work.provenances.reload.count
      wc = HistoryChange.new
      wc.delete_provenance(current_user, @work, @provenance.id)
      wc.save
      @success = true
      respond_to do |format|
        format.js { render :js => "window.location.reload()" }
      end
    else
      @provenances_size = @work.provenances.reload.count
      @success = false
      @errors = @provenance.errors.full_messages.to_sentence
    end
  end

  def create_exhibition
    @exhibition = @work.exhibitions.build(exhibition_params)
    respond_to do |format|
      if @exhibition.save
        format.html { redirect_to edit_admin_work_url(@work), notice: 'Exhibition was successfully created.' }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def create_bibliography
    @bibliography = Bibliography.create(bibliography_params)
    @bibliography_work = BibliographyWork.where(work_id: @work.id, bibliography_id: @bibliography.id).first_or_create
    respond_to do |format|
      if @bibliography_work.save
        format.html { redirect_to edit_admin_work_url(@work), notice: 'Bibliography was successfully created.' }
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def create_suggestion
    @work_suggestion = WorkSuggestion.new(work_suggestion_params)
    respond_to do |format|
      if @work_suggestion.save
        UserMailer.suggest_work_changes(work_suggestion_params[:work_id], work_suggestion_params[:message]).deliver
        format.html { redirect_to admin_works_url, notice: 'Suggestion has been saved and emailed.' }
      else
        format.html { redirect_to admin_works_url, error: 'Suggestion has not been saved and emailed.' }
      end
    end
  end

  def search_contact
    @contacts = Contact.search_contact(params[:term])
    list = @contacts.map { |u| Hash[id: u.id, value: u.name_only] }
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def search
    if params[:search_work].present?
      @works = Work.search_work(
        params[:search_work], params[:work_filter], params[:search_form]
      ).includes(:photos, :default_photo)
                   .references(:photos, :default_photo)
                   .page(params[:page])
    end
    respond_to do |format|
      format.js
    end
  end

  def add_selected_works
    work_ids = params[@associated_name.to_sym][:work_ids] - @associated_object.work_ids.map(&:to_s)
    works = Work.where(id: work_ids)
    respond_to do |format|
      if @associated_works << works
        assoc_chg = HistoryChange.new
        assoc_chg.add_works_to_association(current_user, @associated_object, work_ids)
        assoc_chg.save

        format.js { (@success = true) && render('update_selected_works.js.erb') }
      else
        format.js { @success = false }
      end
    end
  end

  def delete_selected_works
    respond_to do |format|
      if @associated_works.delete(*params[@associated_name.to_sym][:work_ids].reject!(&:empty?))
        @associated_works.each_with_index do |id, index|
          if params[:exhibition_id]
            @associated_object.exhibition_works.where(work_id: id).update_all(position: index + 1)
          elsif params[:bibliography_id]
            @associated_object.bibliography_works.where(work_id: id).update_all(position: index + 1)
          elsif params[:archival_photo_id]
            @associated_object.archival_photo_works.where(work_id: id).update_all(position: index + 1)
          end
        end
        assoc_chg = HistoryChange.new
        assoc_chg.delete_works_from_association(current_user, @associated_object, params[@associated_name.to_sym][:work_ids])
        assoc_chg.save

        format.js { (@success = true) && render('update_selected_works.js.erb') }
      else
        format.js { @success = false }
      end
    end
  end

  def sort_works
    params[:works].each_with_index do |id, index|
      if params[:exhibition_id]
        @associated_object.exhibition_works.where(work_id: id).update_all(position: index + 1)
      elsif params[:bibliography_id]
        @associated_object.bibliography_works.where(work_id: id).update_all(position: index + 1)
      elsif params[:archival_photo_id]
        @associated_object.archival_photo_works.where(work_id: id).update_all(position: index + 1)
      end
    end
    assoc_chg = HistoryChange.new
    assoc_chg.sort_works(current_user, @associated_object)
    assoc_chg.save
    render nothing: true
  end

  def sort_provenances
    params[:provenance].each_with_index do |id, index|
      @work.provenances.find(id).update_attribute(:position, index + 1)
    end
    assoc_chg = HistoryChange.new
    assoc_chg.sort_provenances(current_user, @work)
    assoc_chg.save
    render nothing: true
  end

  def sort_photos
    params[:photo_thumb].each_with_index do |id, index|
      @work.photos.find(id).update_attribute(:thumb_position, index)
    end
    assoc_chg = HistoryChange.new
    assoc_chg.sort_photo_thumbs(current_user, @work)
    assoc_chg.save
    render nothing: true
  end

  def create_archival_photo
    @archival_photo = @work.archival_photos.build(archival_photo_params)
    if archival_photo_params[:date_taken].present?
      @archival_photo.date_taken = Date.strptime(archival_photo_params[:date_taken], '%m-%d-%Y')
    end
    changes = @archival_photo.changes
    if @archival_photo.save
      @work.archival_photos << @archival_photo
      archival_chg = HistoryChange.new
      archival_chg.new_history(changes, current_user, @archival_photo)
      archival_chg.save

      @success = true
    else
      @success = false
      @errors = @archival_photo.errors.full_messages.to_sentence
    end
  end

  def scoped_search
    @works = Kaminari.paginate_array(Work.search_work_all(params[:scoped_search])).page(params[:page])
  end

  def set_provenance_owner
    find_work
    provenance = Provenance.find(params[:provenance_id])
    @provenances = @work.provenances.order('position DESC')
    @provenances.find_each do |prv|
      prv.update_attribute(:is_owner, false)
    end
    provenance.update_attribute(:is_owner, true)
  end

  def hide_work
    find_work
    @work.is_hidden = true
    @work.save
    archival_chg = HistoryChange.new
    archival_chg.hide_work(current_user, @work)
    archival_chg.save
    render nothing: true
  end

  def show_work
    find_work
    @work.is_hidden = false
    @work.save
    archival_chg = HistoryChange.new
    archival_chg.show_work(current_user, @work)
    archival_chg.save
    render nothing: true
  end

  def medium_types
    list = MediumType.where('medium_type LIKE ?', "%#{params[:term]}%")
                     .map { |u| { id: u.id, value: u.medium_type } }
    respond_to do |format|
      format.json { render json: list }
    end
  end

  def export
    @columns = if params[:columns]
                 params[:columns].keys
               else
                 Work.columns.map(&:name)
               end
    @excel_generator = ExcelGenerator.new(processed_columns: @columns)
    @excel_generator.saved_search_id = params[:saved_search_id]
    @excel_generator.processing!
    ExcelGeneratorWorker.perform_async(@excel_generator.id)
    respond_to do |format|
      format.js
    end
  end

  def export_page
    @excel_generator = ExcelGenerator.last_generator(params[:saved_search_id])
    render partial: 'export_excel', locals: { excel_generator: @excel_generator }
  end

  def export_status
    @excel_generator = ExcelGenerator.last_generator(params[:saved_search_id])
    render partial: 'export_button', locals: { excel_generator: @excel_generator }
  end

  def export_download
    @excel_generator = ExcelGenerator.last_generator(params[:saved_search_id])
    if @excel_generator && @excel_generator.finished?
      @excel_generator.downloaded!
      if Rails.env.staging? || Rails.env.production?
        redirect_to @excel_generator.file.url
      else
        send_file File.join(Rails.root, 'public', @excel_generator.file.url)
      end
    else
      redirect_to action: :index
    end
  end

  private

  def find_work
    @work = Work.find(params[:id])
  end

  def find_work_with_histories
    @work = Work.includes('work_changes').find(params[:id])
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_work
    find_work
    @photos = @work.photos.rank(:thumb_position)
    @photos = @photos.sort_by { |photo| photo.is_default ? 0 : 1 }
    @photo = @work.photos.build
    @provenances = @work.provenances.order('position DESC')
    @provenance = @work.provenances.build
    @provenance.build_contact
    @bibliographies = @work.bibliographies.order(sort_date: :asc)
    @bibliography = @work.bibliographies.build
    @exhibitions = @work.exhibitions_parent.order('opening_date ASC').includes(:child_exhibitions)
    @exhibition_length = 0
    @exhibitions.each do |exhibition|
      @exhibition_length += exhibition.child_exhibitions_with_certain_work(@work).size
    end
    @exhibition_length += @exhibitions.size
    @attachments = @work.attachments
    @attachment = @work.attachments.build
    @contact = Contact.new
    @venue = Venue.new
    @venue.build_address
    @venue_contact = @venue.contacts.build
    @venue.build_note
    @publisher = Publisher.new
    @publisher.build_contact
    @archival_photos = @work.archival_photos
    @archival_photo = @work.archival_photos.build
    @archival_photo.build_note
    @bibliography_types = BibliographyType.select('id, bibliography_type').all.order(:bibliography_type).collect { |b| [b.bibliography_type, b.id] }
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
  end

  def set_work_related
    @photos = @work.photos.rank(:thumb_position)
    @photo = @work.photos.build
    @provenances = @work.provenances.order('date_acquired DESC')
    @provenance = @work.provenances.build
    @provenance.build_contact
    @bibliographies = @work.bibliographies.order(sort_date: :asc)
    @bibliography = @work.bibliographies.build
    @exhibitions = @work.exhibitions_parent.order('opening_date ASC').includes(:child_exhibitions)
    @attachments = @work.attachments
    @attachment = @work.attachments.build
    @contact = Contact.new
    @venue = Venue.new
    @venue.build_address
    @venue_contact = @venue.contacts.build
    @venue.build_note
    @publisher = Publisher.new
    @publisher.build_contact
    @archival_photos = @work.archival_photos
    @archival_photo = @work.archival_photos.build
    @archival_photo.build_note
    @bibliography_types = BibliographyType.select('id, bibliography_type').all.order(:bibliography_type).collect { |b| [b.bibliography_type, b.id] }
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
  end

  def set_medium_and_media_type
    @media_types = MediaType.select('id, media_type').all.collect { |x| [x.media_type, x.id] }
    @medium_types = MediumType.select('id, medium_type').all.collect { |x| [x.medium_type, x.id] }
  end

  def find_contacts
    @contacts = Contact.all
    @contacts_select = @contacts.collect { |c| [c.name_only, c.id] }
  end

  # Never trust parameters from the scary internet, only allow the white list through.
  def work_params
    params.require(:work).permit(:title, :date, :current_owner_id, :height,
                                 :width, :dimention_notes, :art_id, :bin, :signed, :tags,
                                 :condition, :framed, :estate_number, :mckee_number, :status, :is_edition,
                                 :inscription, :raisonne_number, :exerpt_id, :file_id, :medium_type_id,
                                 :is_circa, :circa_begin, :circa_end, :circa, :cr_number, :old_cr, :last_known_location,
                                 :last_known_date, :location_note, :gift_or_sale, :media_type_id,
                                 :private_note, :tag_list, note_attributes: [:note, :id, '_destroy'],
                                                           provenances_attributes: [:date_acquired, :date_transfered, :contact_id, :venue_id, :id, '_destroy'],
                                                           photos_attributes: [:photo, :id, '_destroy'])
  end

  def photo_params
    params.require(:photo).permit(:photo) if params[:photo]
  end

  def attachment_params
    if params[:attachment]
      params.require(:attachment).permit(:file_name, :attachment_type, :file_number)
    else
      {}
    end
  end

  def provenance_params
    params.require(:provenance).permit(:contact_id, :date_acquired, :date_transfered, :credit_line, :private_note,
                                       :venue_id, :is_public)
  end

  def exhibition_params
    params.require(:provenance).permit(:contact_id, :date_acquired, :date_transfered, :credit_line, :private_note)
  end

  def bibliography_params
    params.require(:bibliography).permit(:author_id, :entity_id, :bibliography, :bibliography_type_id, :publish_date, :volume, :part, :edition, :pages)
  end

  def work_suggestion_params
    params.require(:work_suggestion).permit(:work_id, :user_id, :message)
  end

  def provenance_attachment_params
    params.require(:attachment).permit(:attachable_type, :attachable_id, :file_name, :is_viewable)
  end

  def set_navbar
    @menu_works = 'active'
  end

  def find_associated_object
    @associated_object = if params[:exhibition_id]
                           Exhibition.find(params[:exhibition_id])
                         elsif params[:bibliography_id]
                           Bibliography.find(params[:bibliography_id])
                         elsif params[:archival_photo_id]
                           ArchivalPhoto.find(params[:archival_photo_id])
    end
    @temp_works = Work.where(id: params[:temp_work_ids]) if params[:temp_work_ids].present?
  end

  def get_associated_works
    @associated_name = @associated_object.class.name.underscore
    @associated_works = @associated_object.works
  end

  def archival_photo_params
    params.require(:archival_photo).permit(:title, :location, :date_taken, :subject, :negative_id,
                                           :storage_location, :contact_id, note_attributes: [:note, :id, '_destroy'])
  end

  def thumbnail_or_list
    if params[:view_type] == 'thumbnail_view'
      session[:view_type_work] = 'thumbnail_view'
    elsif params[:view_type] == 'listing_view'
      session[:view_type_work] = 'listing_view'
    end
    if session[:view_type_work].blank?
      session[:view_type_work] = 'listing_view'
      @list = true
    end
    if session[:view_type_work] == 'thumbnail_view'
      @list = false
      if params['order'] == 'cr_number' && params[:direction] == 'asc'
        session[:admin_works_order] = 'cr_number_asc'
      elsif params['order'] == 'cr_number' && params[:direction] == 'desc'
        session[:admin_works_order] = 'cr_number_desc'
      elsif params['order'] == 'year' && params[:direction] == 'asc'
        session[:admin_works_order] = 'year_asc'
      elsif params['order'] == 'year' && params[:direction] == 'desc'
        session[:admin_works_order] = 'year_desc'
      else
        session[:admin_works_order] = params[:order]
      end
    else
      @list = true
      session[:admin_works_order] = params[:order]
    end
  end

  def get_history_changes
    @work_changes = @work.history_changes.order('created_at desc').page(params[:page])
  end

  def update_photos_and_attachments
    photos = @work.photos.rank(:thumb_position)
    if photos.present?
      photos.each do |photo|
        photo.photo.recreate_versions!
        photo.save!
      end
    end

    attachments = @work.attachments
    if attachments.present?
      attachments.each do |attachment|
        attachment.file_name.recreate_versions!
        attachment.save!
      end
    end
  end
end
