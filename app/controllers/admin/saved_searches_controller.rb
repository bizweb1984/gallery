class Admin::SavedSearchesController < AdminController
  before_action :find_saved_search, only: [:edit, :destroy]

  def new
    get_saved_search_type
    get_medium_type
    get_status
  end

  def edit
    get_saved_search_type
    get_medium_type
    get_status
  end

  def destroy
    @saved_search.destroy

    respond_to do |format|
      format.js
    end
  end

  private

  def find_saved_search
    @saved_search = SavedSearch.find(params[:id])
  end

  def get_saved_search_type
    @saved_search_type = params[:saved_search_type]
  end

  def get_medium_type
    if params[:search].present? && params[:search][:medium_type].present?
      medium_type = MediumType.find(params[:search][:medium_type])
      @medium_type = medium_type.medium_type if medium_type.present?
    end
  end

  def get_status
    if params[:search].present? && params[:search][:status].present?
      @status = params[:search][:status]
    end
  end
end
