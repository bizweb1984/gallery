class Admin::PublishersController < AdminController
  def create
    publisher = Publisher.new(publisher_params)
    changes = publisher.changes.merge(publisher.contact.changes)
    if publisher.save
      publisher_chg = HistoryChange.new
      publisher_chg.new_publisher(changes, current_user, publisher)
      publisher_chg.save
      @success = true
    else
      @success = false
    end
  end

  def search
    @publisher = Publisher.search_publisher(params[:term])
    list = @publisher.map {|p| Hash[ id: p.id, value: p.publisher_name]}
    respond_to do |format|
      format.json { render :json => list}
    end
  end

  private

  def publisher_params
    params.require(:publisher).permit(:publisher_name,
      :contact_attributes => [:honorific, :first_name, :last_name, :title, :company, :phone, :fax, :website,
      :email, :id, "_destroy"])
  end
end

