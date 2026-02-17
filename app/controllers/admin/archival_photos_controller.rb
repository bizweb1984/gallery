class Admin::ArchivalPhotosController < AdminController
  before_action :set_navbar
  before_action :find_archival_photo, only: [:show, :edit, :update, :destroy, :history]
  before_action :set_contact, only: [:new, :create, :edit, :update, :create_photo]
  before_action :thumbnail_or_list

  load_and_authorize_resource

  def index
    if @list
      @list_view = 'archival_photos_grid'
      @archival_photos = initialize_grid(
        ArchivalPhoto.for_grid(params), include: [:contact, :works]
      )
    else
      @list_view = 'thumbnail_view'
      if params[:limit]
        @archival_photos = ArchivalPhoto.all.page(params[:page]).per(params[:limit])
      else
        @archival_photos = ArchivalPhoto.all.page(params[:page]).per(24)
      end
    end
  end

  def show; end

  def new
    @archival_photo = ArchivalPhoto.new
    @photo = @archival_photo.build_photo
  end

  def create
    @archival_photo = ArchivalPhoto.new(archival_photo_params)
    changes = @archival_photo.attributes
    respond_to do |format|
      if @archival_photo.save
        archival_chg = HistoryChange.new
        archival_chg.new_history(changes, current_user, @archival_photo)
        archival_chg.save

        format.html { redirect_to edit_admin_archival_photo_path(@archival_photo), notice: 'Archival photo was successfully created.' }
        format.json { render action: 'show', status: :created, location: @archival_photo }
      else
        @photo = @archival_photo.photo.present? ? @archival_photo.photo : @archival_photo.build_photo
        flash.now['error'] = @archival_photo.errors.full_messages.to_sentence
        format.html { render action: 'new' }
        format.json { render json: @archival_photo.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
    @archival_photo_works = @archival_photo.works
    @photo = @archival_photo.photo.present? ? @archival_photo.photo : @archival_photo.build_photo
    @archival_photo.note.present? ? @archival_photo.note : @archival_photo.build_note
  end

  def update
    @archival_photo.assign_attributes(archival_photo_params)
    changes = @archival_photo.changes.merge(@archival_photo.note.changes)
    respond_to do |format|
      if @archival_photo.save
        archival_chg = HistoryChange.new
        archival_chg.edit_history(changes, current_user, @archival_photo)
        archival_chg.save

        format.html { redirect_to edit_admin_archival_photo_path(@archival_photo), notice: 'Archival photo was successfully updated.' }
        format.json { head :no_content }
      else
        @photo = @archival_photo.photo.present? ? @archival_photo.photo : @archival_photo.build_photo
        flash.now['error'] = @archival_photo.errors.full_messages.to_sentence
        format.html { render action: 'edit' }
        format.json { render json: @archival_photo.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @archival_photo.destroy
    archival_chg = HistoryChange.new
    archival_chg.delete_history(current_user, @archival_photo)
    archival_chg.save

    respond_to do |format|
      format.html { redirect_to admin_archival_photos_url }
      format.json { head :no_content }
    end
  end

  def history
    @archival_photo_changes = @archival_photo.history_changes.order('created_at desc').page(params[:page])
  end

  def create_photo
    if params[:id]
      @archival_photo = ArchivalPhoto.find(params[:id])
      @photo = @archival_photo.build_photo(photo_params) unless @archival_photo.photo.present?
    else
      @archival_photo = ArchivalPhoto.new
      @archival_photo.build_note
      @archival_photo.build_photo(photo_params)
    end
    respond_to do |format|
      if @photo.present? ? @photo.save : (@archival_photo.new_record? ? @archival_photo.save(validate: false) : @archival_photo.photo.update_attributes(photo_params))
        archival_chg = HistoryChange.new
        archival_chg.new_photo(current_user, @archival_photo)
        archival_chg.save

        format.html do
          redirect_to edit_admin_archival_photo_url(@archival_photo),
                      notice: 'Photo was successfully created.'
        end
      else
        format.html { render action: 'edit' }
      end
    end
  end

  def scoped_search
    @archival_photos_grid = initialize_grid(ArchivalPhoto.search_for(params[:scoped_search]), include: :contact)
  end

  def search
    @archival_photos = ArchivalPhoto.search_archival_photo(params[:archival_photo_filter], params[:search_archival_photo]).page(params[:page]) if params[:search_archival_photo].present?
    respond_to do |format|
      format.js
    end
  end

  private

  def find_archival_photo
    @archival_photo = ArchivalPhoto.find(params[:id])
  end

  def archival_photo_params
    params.require(:archival_photo).permit(:title, :location, :date_taken, :subject, :negative_id,
                                           :storage_location, :contact_id, :permission_for_use, note_attributes: [:note, :id, '_destroy'])
  end

  def photo_params
    params.require(:photo).permit(:photo) if params[:photo]
  end

  def set_contact
    @contact = Contact.new
  end

  def set_navbar
    @menu_archival_photos = 'active'
  end

  def thumbnail_or_list
    if params[:view_type] == 'thumbnail_view'
      session[:view_type_archival] = 'thumbnail_view'
    elsif params[:view_type] == 'listing_view'
      session[:view_type_archival] = 'listing_view'
    end
    if session[:view_type_archival].blank?
      session[:view_type_archival] = 'listing_view'
      @list = true
    end
    @list = if session[:view_type_archival] == 'thumbnail_view'
              false
            else
              true
            end
  end
end
