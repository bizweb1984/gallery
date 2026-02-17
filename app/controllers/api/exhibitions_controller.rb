class Api::ExhibitionsController < ApiController
  def index
    begin
      @exhibitions = Exhibition.api(api_params)

      respond_to do |format|
        format.html  { render :xml => @exhibitions }
        format.xml  { render :xml => @exhibitions }
      end
    rescue ActiveRecord::StatementInvalid
      @exhibitions = []

      respond_to do |format|
        format.html  { render :xml => @exhibitions }
        format.xml  { render :xml => @exhibitions }
      end
    end
  end

  def new
    @exhibition = Exhibition.new(api_params)
    set_date_object
    if @exhibition.save
      render :status => 200, :text => "Exhibition was successfully created."
    else
      render :status => 500, :text => @exhibition.errors.full_messages.to_sentence
    end
  end

  def edit
    @exhibition = Exhibition.find(params[:id])
    @exhibition.assign_attributes(api_params)
    set_date_object
    if @exhibition.save
      render :status => 200, :text => "Exhibition was successfully updated."
    else
      render :status => 500, :text => @exhibition.errors.full_messages.to_sentence
    end
  end

  private
  def api_params
    params.permit(:begin, :end, :search, :column, :id, :exhibition_title, :group_show, :venue_id, :parent_id, :opening_date,
      :closing_date, :venue_name, :note_content, :excerpt_content, :original_exhibition, :is_exhibition_work, :exhibition_date_string)
  end

  def set_date_object
    if api_params[:opening_date].present?
      @exhibition.opening_date = Date.strptime(api_params[:opening_date], '%m-%d-%Y')
    end
    if api_params[:closing_date].present?
      @exhibition.closing_date = Date.strptime(api_params[:closing_date], '%m-%d-%Y')
    end
    if api_params[:venue_name].present?
      @venue = Venue.where(venue_name: api_params[:venue_name]).first_or_create
      @venue.address.present? ? @venue.address : @venue.build_address
      @contacts = @venue.contacts
      @venue.save
      @exhibition.venue = @venue
    end
    if api_params[:excerpt_content].present?
      if @exhibition.excerpt
        @exhibition.excerpt.update_attributes(excerpt: api_params[:excerpt_content])
      else
        @excerpt = Excerpt.create(excerpt: api_params[:excerpt_content])
        @exhibition.excerpt = @excerpt
      end
    else
      unless @exhibition.excerpt
        @excerpt = Excerpt.create
        @exhibition.excerpt = @excerpt
      end
    end
    if api_params[:note_content].present?
      if @exhibition.note
        @exhibition.note.update_attributes(note: api_params[:note_content])
      else
        @note = Note.create(note: api_params[:note_content])
        @exhibition.note = @note
      end
    else
      unless @exhibition.note
        @note = Note.create
        @exhibition.note = @note
      end
    end
    if api_params[:original_exhibition].present?
      @original_exhibition = Exhibition.where(exhibition_title: api_params[:original_exhibition])
      @exhibition.previous_exhibition = @original_exhibition.first if @original_exhibition.present?
    end
  end
end
