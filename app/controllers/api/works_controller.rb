class Api::WorksController < ApiController
  def index
    @works = Work.api(api_params)

    respond_to do |format|
      format.html { render xml: @works }
      format.xml { render xml: @works }
    end
  rescue ActiveRecord::StatementInvalid
    @works = []

    respond_to do |format|
      format.html { render xml: @works }
      format.xml { render xml: @works }
    end
  end

  def new
    @work = Work.new(api_params)
    set_date_object
    if @work.save
      render status: 200, text: 'Work was successfully created.'
    else
      render status: 500, text: @work.errors.full_messages.to_sentence
    end
  end

  def edit
    @work = Work.find(params[:id])
    @work.assign_attributes(api_params)
    set_date_object
    if @work.save
      render status: 200, text: 'Work was successfully updated.'
    else
      render status: 500, text: @work.errors.full_messages.to_sentence
    end
  end

  def new_photo
    if file_params[:file]
      tempfile = Tempfile.new('photoupload')
      tempfile.binmode
      tempfile.write(Base64.decode64(file_params[:file]))
      tempfile.rewind

      photo = ActionDispatch::Http::UploadedFile.new(tempfile: tempfile, filename: file_params[:filename])

      work = Work.find(params[:id])
      @photo = work.photos.build
      @photo.photo = photo
      @photo.is_viewable = photo_params[:is_viewable]
      @photo.position = photo_params[:position]
      @photo.is_zoom_on = photo_params[:is_zoom_on]
      @photo.is_default = photo_params[:is_default]
      @photo.is_locked = photo_params[:is_locked]

      if @photo.save
        render status: 200, text: 'Photo was successfully updated.'
      else
        render status: 500, text: @photo.errors.full_messages.to_sentence
      end
    else
      render status: 500, text: @photo.errors.full_messages.to_sentence
    end
  end

  def delete_photo
    @photo = Photo.find(params[:id])
    if @photo.destroy
      render status: 200, text: 'Photo was successfully deleted.'
    else
      render status: 500, text: @photo.errors.full_messages.to_sentence
    end
  end

  def photo
    @photo = Photo.find(params[:id])
    @photo.is_viewable = true
    @photo.position = 1

    respond_to do |format|
      format.html { render xml: @photo }
      format.xml { render xml: @photo }
    end
  end

  private

  def api_params
    params.permit(:begin, :end, :search, :column, :id, :title, :date, :height,
                  :width, :dimention_notes, :art_id, :bin, :signed, :tag_list,
                  :condition, :estate_number, :mckee_number, :status, :is_edition,
                  :inscription, :raisonne_number, :exerpt_id, :created_at, :updated_at,
                  :media_type_id, :excerpt_id, :last_known_location, :last_known_date,
                  :medium_type_id, :cr_number, :old_cr, :location_note, :gift_or_sale, :is_circa,
                  :default_photo_id, :circa_begin, :circa_end, :private_note, :note_content)
  end

  def file_params
    params.permit(:id, :file, :filename)
  end

  def photo_params
    params.permit(:is_viewable, :position, :is_zoom_on)
  end

  def set_date_object
    if api_params[:date].present?
      @work.date = Date.strptime(api_params[:date], '%m-%d-%Y')
    end
    if api_params[:last_known_date].present?
      @work.last_known_date = Date.strptime(api_params[:last_known_date], '%m-%d-%Y')
    end
    if api_params[:gift_or_sale].present?
      @work.gift_or_sale = Date.strptime(api_params[:gift_or_sale], '%m-%d-%Y')
    end
    if api_params[:note_content].present?
      if @work.note
        @work.note.update_attributes(note: api_params[:note_content])
      else
        @note = Note.create(note: api_params[:note_content])
        @work.note = @note
      end
    end
  end
end
