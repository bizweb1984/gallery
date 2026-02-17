class Admin::SavedRecordsetsController < AdminController
  before_action :find_saved_recordset, :only => [:edit, :destroy]
  before_action :get_saved_recordset_type, :only => [:new, :edit]

  def new
  end

  def edit
    @works = Work.where(id: @saved_recordset.saved_search['ids'])
    @exhibitions = Exhibition.where(id: @saved_recordset.saved_search['ids'])
    @bibliographies = Bibliography.where(id: params[:search][:ids])
  end

  def destroy
    @saved_recordset.destroy

    respond_to do |format|
      format.js
    end
  end

  private

  def find_saved_recordset
    @saved_recordset = SavedSearch.find(params[:id])
  end

  def get_saved_recordset_type
    @saved_recordset_type = params[:saved_recordset_type]
  end
end
