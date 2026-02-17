class Api::ProvenancesController < ApiController
  def index
    begin
      @provenances = Provenance.api(api_params)

      respond_to do |format|
        format.html  { render :xml => @provenances }
        format.xml  { render :xml => @provenances }
      end
    rescue ActiveRecord::StatementInvalid
      @provenances = []

      respond_to do |format|
        format.html  { render :xml => @provenances }
        format.xml  { render :xml => @provenances }
      end
    end
  end

  def new
    @provenance = Provenance.new(api_params)
    set_date_object

    if @provenance.save
      render :status => 200, :text => "Provenance was successfully created."
    else
      render :status => 500, :text => @provenance.errors.full_messages.to_sentence
    end
  end

  def edit
    @provenance = Provenance.find(params[:id])
    @provenance.assign_attributes(api_params)
    set_date_object
    if @provenance.save
      render :status => 200, :text => "Provenance was successfully updated."
    else
      render :status => 500, :text => @provenance.errors.full_messages.to_sentence
    end
  end

  private
  def api_params
    params.permit(:begin, :end, :search, :column, :work_id, :edition_id, :contact_id, :credit_line, :private_note,
      :position, :is_owner, :venue_id, :date_acquired, :date_transfered, :note_content, :is_public)
  end

  def set_date_object
    if api_params[:date_acquired].present?
      @provenance.date_acquired = Date.strptime(api_params[:date_acquired], '%m-%d-%Y')
    end
    if api_params[:date_transfered].present?
      @provenance.date_transfered = Date.strptime(api_params[:date_transfered], '%m-%d-%Y')
    end
    if api_params[:note_content].present?
      if @provenance.note
        @provenance.note.update_attributes(note: api_params[:note_content])
      else
        @note = Note.create(note: api_params[:note_content])
        @provenance.note = @note
      end
    end
  end
end
