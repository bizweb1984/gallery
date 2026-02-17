class Api::BibliographiesController < ApiController
  def index
    begin
      @bibliographies = Bibliography.api(api_params)

      respond_to do |format|
        format.html  { render :xml => @bibliographies }
        format.xml  { render :xml => @bibliographies }
      end
    rescue ActiveRecord::StatementInvalid
      @bibliographies = []

      respond_to do |format|
        format.html  { render :xml => @bibliographies }
        format.xml  { render :xml => @bibliographies }
      end
    end
  end

  def new
    @bibliography = Bibliography.new(api_params)
    set_date_object
    if @bibliography.save
      render :status => 200, :text => "Bibliography was successfully created."
    else
      render :status => 500, :text => @bibliography.errors.full_messages.to_sentence
    end
  end

  def edit
    @bibliography = Bibliography.find(params[:id])
    @bibliography.assign_attributes(api_params)
    set_date_object
    if @bibliography.save
      render :status => 200, :text => "Bibliography was successfully updated."
    else
      render :status => 500, :text => @bibliography.errors.full_messages.to_sentence
    end
  end

  private
  def api_params
    params.permit(:begin, :end, :search, :column, :bibliography, :bibliography_type_id, :reference_number, :owned,
      :in_out, :author_id, :publication_date, :sort_date, :venue_id, :publication_city, :auction_title, :entity_id,
      :auction_date, :edition, :part, :volume, :pages, :editor, :ref_book_title, :mag_or_newspaper_name, :caption, :url,
      :date_accessed, :section, :university, :scene, :distributor, :contributor, :medium, :details, :comment,
      :original_pub_date, :journal_name, :sponsor, :duration, :size, :verbose_entry, :id, :venue_name, :author_name,
      :note_content, :excerpt_content, :entity_name, :short_entry, :is_bibliography_work, :updated_time, :created_time, :is_hidden)
  end

  def set_date_object
    if api_params[:publish_date].present?
      @bibliography.publish_date = Date.strptime(api_params[:publish_date], '%m-%d-%Y')
    end
    if api_params[:sort_date].present?
      @bibliography.sort_date = Date.strptime(api_params[:sort_date], '%m-%d-%Y')
    end
    if api_params[:auction_date].present?
      @bibliography.auction_date = Date.strptime(api_params[:auction_date], '%m-%d-%Y')
    end
    if api_params[:date_accessed].present?
      @bibliography.date_accessed = Date.strptime(api_params[:date_accessed], '%m-%d-%Y')
    end
    if api_params[:updated_time].present?
      @bibliography.updated_at = Time.strptime(api_params[:updated_time], '%m-%d-%Y %H:%M')
    end
    if api_params[:created_time].present?
      @bibliography.created_at = Time.strptime(api_params[:created_time], '%m-%d-%Y %H:%M')
    end
    if api_params[:venue_name].present?
      @venue = Venue.where(venue_name: api_params[:venue_name]).first_or_create
      @bibliography.venue = @venue
    end
    if api_params[:excerpt_content].present?
      if @bibliography.excerpt
        @bibliography.excerpt.update_attributes(excerpt: api_params[:excerpt_content])
      else
        @excerpt = Excerpt.create(excerpt: api_params[:excerpt_content])
        @bibliography.excerpt = @excerpt
      end
    end
    if api_params[:author_name].present?
      term = api_params[:author_name]
      @author = Contact.where(["first_name like ? or last_name like ? or concat(first_name, ' ', last_name) like ?", '%'+term+'%', '%'+term+'%', '%'+term+'%']).first
      unless @author.present?
        @author = Contact.create({first_name: term})
      end
      @bibliography.author = @author
    end
    if api_params[:entity_name].present?
      @publisher = Publisher.where(publisher_name: api_params[:entity_name]).first_or_create
      @bibliography.entity = @publisher
    end
    if api_params[:note_content].present?
      if @bibliography.note
        @bibliography.note.update_attributes(note: api_params[:note_content])
      else
        @note = Note.create(note: api_params[:note_content])
        @bibliography.note = @note
      end
    end
  end
end
