class Admin::BibliographiesController < AdminController
  before_action :set_navbar
  before_action :find_bibliography,
   only: [:show, :edit, :update, :destroy, :history, :create_photo, :edit_note,
          :mark_important, :update_verbose_entry, :mark_verbose_entry_as_issue,
          :mark_verbose_entry_complete, :update_note_issue,
          :save_editor_history, :delete_editor_history]
  before_action :get_bibliography_types, only: [:new, :create, :edit, :update, :create_photo]
  before_action :get_form_name, only: [:new, :create, :edit, :update, :create_photo]
  before_action :set_new_relation, only: [:edit, :update, :create_photo]

  load_and_authorize_resource
  skip_load_resource only: :update_note

  def index
    if params[:search]
      @bibliographies_grid = initialize_grid(
        Bibliography.advanced_search(params[:search])
                    .order('bibliographies.sort_date asc')
      )
      # if params[:search][:save_search]
      #   SavedSearch.save_advanced_search(params[:search], 'bibliographies')
      # end

      if params[:save_recordset]
        search = Bibliography.where(id: params[:search][:ids])

        if params[:search][:ids]
          if params[:search][:set_id].present?
            SavedSearch.update_recordset(params[:search])
            redirect_to(admin_bibliographies_path(search: SavedSearch.find(params[:search][:set_id]).saved_search)) && return
          else
            if SavedSearch.bibliography_recordsets.find_by_title(params[:search][:set_title].tr('+', ' ')).present?
              flash[:error] = 'Recordset name already taken'
              params[:search].delete(:set_title)
              @bibliographies = search.page(params[:page]).per(@per)
            else
              @bibliographies = search.page(params[:page]).per(@per)
              SavedSearch.create(saved_search: params[:search].to_hash, saved_search_type: 'bibliography_recordsets', title: params[:search][:set_title])
            end
          end
        elsif params[:search][:set_id]
          flash[:error] = 'Recordset name already taken'
          flash[:error] = 'Please select at least one record from list to append' unless SavedSearch.update_recordset(params[:search])

          redirect_to(admin_bibliographies_path) && return
        else
          flash[:error] = 'Please select at least one record from list to add recordset'
          params[:search].delete(:set_title)

          redirect_to(admin_bibliographies_path) && return
        end
      else
        search = Bibliography.advanced_search(params[:search])
        @bibliographies = search.page(params[:page]).per(@per)
        if params[:search][:save_search]
          SavedSearch.save_advanced_search(params[:search], 'bibliographies')
        end
      end
    else
      @bibliographies_grid = initialize_grid(
        Bibliography.includes(:author, :venue, :note)
                    .references(:author, :venue, :note)
                    .order('bibliographies.sort_date asc')
      )
    end
    @saved_searches = SavedSearch.bibliographies
    @saved_recordsets = SavedSearch.bibliography_recordsets
  end

  def show; end

  def new
    @bibliography = Bibliography.new
    set_new_relation
  end

  def create
    @bibliography = Bibliography.new(bibliography_params)
    set_new_relation
    set_date_object

    changes = @bibliography.changes
    changes.merge!(@bibliography.note.changes) if @bibliography.note.present?
    changes.merge!(@bibliography.excerpt.changes) if @bibliography.excerpt.present?
    respond_to do |format|
      if @bibliography.save
        biblio_chg = HistoryChange.new
        biblio_chg.new_history(changes, current_user, @bibliography)
        biblio_chg.save

        if bibliography_params[:work_ids].present?
          works = Work.where(id: bibliography_params[:work_ids].reject!(&:blank?))
          if @bibliography.works << works
            biblio_chg = HistoryChange.new
            biblio_chg.add_works_to_association(current_user, @bibliography, bibliography_params[:work_ids])
            biblio_chg.save
          end
        end

        format.html { redirect_to edit_admin_bibliography_path(@bibliography), notice: 'Bibliography was successfully created.' }
        format.json { render action: 'show', status: :created, location: @bibliography }
        format.js   { @success = true }
      else
        flash.now['error'] = @bibliography.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @bibliography.errors, status: :unprocessable_entity }
        format.js   { @success = false }
      end
    end
  end

  def edit; end

  def update
    attr_changes = get_attr_changes
    @bibliography.assign_attributes(bibliography_params)
    set_date_object
    changes = @bibliography.changes
    changes.merge!(@bibliography.note.changes) if @bibliography.note.present?
    changes.merge!(@bibliography.excerpt.changes) if @bibliography.excerpt.present?
    respond_to do |format|
      if @bibliography.save
        biblio_chg = HistoryChange.new
        biblio_chg.edit_history(changes, current_user, @bibliography)
        biblio_chg.save

        format.html { redirect_to edit_admin_bibliography_path(@bibliography), notice: 'Bibliography was successfully updated.' }
        format.json { head :no_content }
      else
        flash.now['error'] = @bibliography.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @bibliography.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @bibliography.destroy
    biblio_chg = HistoryChange.new
    biblio_chg.delete_history(current_user, @bibliography)
    biblio_chg.save

    respond_to do |format|
      format.html { redirect_to admin_bibliographies_url }
      format.json { head :no_content }
    end
  end

  def history
    @bibliography_changes = @bibliography.history_changes.order('created_at desc').page(params[:page])
  end

  def create_photo
    if @photo.present? && @photo.new_record?
      @new_photo = @bibliography.build_photo(photo_params)
    end
    respond_to do |format|
      if @new_photo.present? ? @new_photo.save : @photo.update_attributes(photo_params)
        biblio_chg = HistoryChange.new
        biblio_chg.new_photo(current_user, @bibliography)
        biblio_chg.save

        format.html do
          redirect_to edit_admin_bibliography_url(@bibliography),
                      notice: 'Photo was successfully created.'
        end
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def update_selected_temp_works
    @temp_works = Work.where(id: params[:temp_work_ids])
  end

  def scoped_search
    @bibliographies_grid = initialize_grid(Bibliography.search_for(params[:scoped_search]))
  end

  def edit_note
    @bibliography_work = @bibliography.bibliography_works.where(work_id: params[:work_id]).first
    @bibliography_work.build_note if @bibliography_work.note.nil?
  end

  def update_note
    @bibliography_work = BibliographyWork.find(params[:id])
    @bibliography_work.assign_attributes(bibliography_work_params)
    changes = @bibliography_work.changes.merge(@bibliography_work.note.changes)
    if @bibliography_work.save
      biblio_work_chg = HistoryChange.new
      biblio_work_chg.edit_associated_work_note(changes, current_user, @bibliography_work.work, @bibliography_work.bibliography)
      biblio_work_chg.save

      @success = true
    else
      @success = false
    end
  end

  def mark_important
    @bibliography.is_important = if @bibliography.is_important?
                                   false
                                 else
                                   true
                                 end
    @bibliography.save
    biblio_chg = HistoryChange.new
    biblio_chg.mark_important_biblio(current_user, @bibliography)
    biblio_chg.save
    render nothing: true
  end

  def editor
    @per = params[:per].present? ? params[:per] : 20
    @order = params[:order].present? ? params[:order] : 'sort_date DESC'

    if params[:q].present?
      @biblio_id = params[:q][:biblio_id] ? params[:q][:biblio_id] : ''
      @bibliography = params[:q][:bibliography] ? params[:q][:bibliography] : ''
      @issue = params[:q][:issue] ? params[:q][:issue] : ''
      @bibliographies = Bibliography.editor_search(params[:q]).page(params[:page]).per(@per).order(@order)
    else
      @bibliographies = Bibliography.page(params[:page]).per(@per).order(@order)
    end
  end

  def update_verbose_entry
    @bibliography.assign_attributes(bibliography_params)
    if @bibliography.verbose_entry_changed?
      changes = @bibliography.changes
      @bibliography.save
      biblio_chg = HistoryChange.new
      biblio_chg.edit_history(changes, current_user, @bibliography)
      biblio_chg.save
    end
    render nothing: true
  end

  def mark_verbose_entry_as_issue
    @bibliography.issue = (@bibliography.issue? ? false : true)
    @bibliography.is_complete = false if @bibliography.is_complete?
    @bibliography.save
    biblio_chg = HistoryChange.new
    biblio_chg.mark_as_issue_verbose_entry_biblio(current_user, @bibliography)
    biblio_chg.save
  end

  def mark_verbose_entry_complete
    @bibliography.is_complete = (@bibliography.is_complete? ? false : true)
    @bibliography.save
    biblio_chg = HistoryChange.new
    biblio_chg.mark_complete_verbose_entry_biblio(current_user, @bibliography)
    biblio_chg.save
    render nothing: true
  end

  def update_note_issue
    @bibliography.assign_attributes(bibliography_params)
    if @bibliography.note_issue_changed?
      changes = @bibliography.changes
      @bibliography.save
      biblio_chg = HistoryChange.new
      biblio_chg.edit_history(changes, current_user, @bibliography)
      biblio_chg.save
    end
    render nothing: true
  end

  def save_editor_history
    old_entries = @bibliography.original_verbose_entries.last
    if old_entries.entry != params[:text]
      @bibliography.original_verbose_entries << OriginalVerboseEntry.create(entry: params[:text])
    end
    render nothing: true
  end

  def delete_editor_history
    if @bibliography.original_verbose_entries.present?
      original_verbose_entry = @bibliography.original_verbose_entries.last
      @verbose_entry = original_verbose_entry.clone
      original_verbose_entry.destroy
      render text: @verbose_entry.entry
    else
      render text: ''
    end
  end

  private

  def find_bibliography
    @bibliography = Bibliography.find(params[:id])
  end

  def bibliography_params
    params.require(:bibliography).permit(:bibliography, :bibliography_type_id, :reference_number, :owned,
                                         :in_out, :author_id, :publication_date, :sort_date, :venue_id, :publication_city, :auction_title, :entity_id,
                                         :auction_date, :edition, :part, :volume, :pages, :editor, :ref_book_title, :mag_or_newspaper_name, :caption, :url,
                                         :date_accessed, :section, :university, :scene, :distributor, :contributor, :medium, :details, :comment, :book_title,
                                         :original_pub_date, :journal_name, :sponsor, :duration, :size, :verbose_entry, :short_entry, :is_bibliography_work, :is_hidden,
                                         :is_important, :exhibition_catalogue_title, :exhibition_catalogue_date_from, :exhibition_catalogue_date_to, :issue, :note_issue,
                                         :is_complete, { work_ids: [] }, excerpt_attributes: [:excerpt, :id, '_destroy'], note_attributes: [:note, :id, '_destroy'])
  end

  def set_date_object
    if bibliography_params[:publish_date].present?
      @bibliography.publish_date = Date.strptime(bibliography_params[:publish_date], '%m-%d-%Y')
    end
    if bibliography_params[:sort_date].present?
      @bibliography.sort_date = Date.strptime(bibliography_params[:sort_date], '%m-%d-%Y')
    end
    if bibliography_params[:auction_date].present?
      @bibliography.auction_date = Date.strptime(bibliography_params[:auction_date], '%m-%d-%Y')
    end
    if bibliography_params[:date_accessed].present?
      @bibliography.date_accessed = Date.strptime(bibliography_params[:date_accessed], '%m-%d-%Y')
    end
    if bibliography_params[:exhibition_catalogue_date_from].present?
      @bibliography.exhibition_catalogue_date_from = Date.strptime(bibliography_params[:exhibition_catalogue_date_from], '%m-%d-%Y')
    end
    if bibliography_params[:exhibition_catalogue_date_to].present?
      @bibliography.exhibition_catalogue_date_to = Date.strptime(bibliography_params[:exhibition_catalogue_date_to], '%m-%d-%Y')
    end
  end

  def get_bibliography_types
    @bibliography_types = BibliographyType.select('id, bibliography_type').all.order(:bibliography_type).collect { |b| [b.bibliography_type, b.id] }
  end

  def get_form_name
    if params[:bibliography].present? && bibliography_params[:bibliography_type_id].present?
      @bibliography_type = BibliographyType.find(bibliography_params[:bibliography_type_id])
      @form_name = @bibliography_type.bibliography_type.parameterize('_')
    elsif params[:action] == 'edit' || params[:action] == 'create_photo'
      @form_name = @bibliography.bibliography_type.bibliography_type.parameterize('_')
    else
      @form_name = ''
    end
  end

  def photo_params
    params.require(:photo).permit(:photo) if params[:photo]
  end

  def bibliography_work_params
    params.require(:bibliography_work).permit(note_attributes: [:note, :id, '_destroy']) if params[:bibliography_work]
  end

  def set_new_relation
    @venue = Venue.new
    @venue.build_address
    @new_contact = Contact.new
    @contact = @venue.contacts.build
    @publisher = Publisher.new
    @publisher.build_contact
    @original_venues = Venue.where(parent_id: nil).collect { |v| [v.venue_name, v.id] }
    @bibliography.excerpt.present? ? @bibliography.excerpt : @bibliography.build_excerpt
    @bibliography.note.present? ? @bibliography.note : @bibliography.build_note
    @bibliography_works = @bibliography.works.order_by_parameter("cr_number_desc")
    @photo = @bibliography.photo.present? ? @bibliography.photo : @bibliography.build_photo
  end

  def get_attr_changes
    attr_writers = [:publication_date, :publication_city, :auction_date, :university, :journal_name, :caption,
                    :mag_or_newspaper_name, :url, :date_accessed, :ref_book_title, :scene, :distributor, :auction_title,
                    :editor, :section, :sponsor, :duration, :size, :medium, :contributor, :details, :original_pub_date,
                    :venue_name, :author_name, :note_content, :excerpt_content, :entity_name, :updated_time, :created_time,
                    :book_title, :exhibition_catalogue_title, :exhibition_catalogue_date_from, :exhibition_catalogue_date_to]
    attr_writer_changes = {}
    attr_writers.each do |key|
      if bibliography_params[key].present? && bibliography_params[key] != @bibliography.send(key)
        attr_writer_changes[key.to_s] = [@bibliography.send(key), bibliography_params[key]]
      end
    end
    attr_writer_changes
  end

  def set_navbar
    @menu_bibliographies = 'active'
  end
end
