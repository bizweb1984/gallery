class Api::BibliographyTypesController < ApiController
  def index
    begin
      @bibliograpy_types = BibliographyType.api(api_params)

      respond_to do |format|
        format.html  { render :xml => @bibliograpy_types }
        format.xml  { render :xml => @bibliograpy_types }
      end
    rescue ActiveRecord::StatementInvalid
      @bibliograpy_types = []

      respond_to do |format|
        format.html  { render :xml => @bibliograpy_types }
        format.xml  { render :xml => @bibliograpy_types }
      end
    end
  end

  def new
    bibliography_type = BibliographyType.new(bibliography_type: params[:bibliography_type])
    if bibliography_type.save
      render :status => 200, :text => "Bibliography type was successfully created."
    else
      render :status => 500, :text => bibliography_type.errors.full_messages.to_sentence
    end
  end

  def edit
    bibliography_type = BibliographyType.find(params[:id])
    bibliography_type.assign_attributes(bibliography_type: params[:bibliography_type])
    if bibliography_type.save
      render :status => 200, :text => "Bibliography type was successfully updated."
    else
      render :status => 500, :text => bibliography_type.errors.full_messages.to_sentence
    end
  end

  private
  def api_params
    params.permit(:begin, :end, :search, :column)
  end
end
