class Api::ContactsController < ApiController
  def index
    @contacts = Contact.api(api_params)

    respond_to do |format|
      format.html { render xml: @contacts }
      format.xml { render xml: @contacts }
    end
  rescue ActiveRecord::StatementInvalid
    @contacts = []

    respond_to do |format|
      format.html { render xml: @contacts }
      format.xml { render xml: @contacts }
    end
  end

  def new
    @contact = Contact.new(api_params)
    set_contact_params
    if @contact.save
      render status: 200, text: 'Contact was successfully created.'
    else
      render status: 500, text: @contact.errors.full_messages.to_sentence
    end
  end

  def edit
    @contact = Contact.find(params[:id])
    @contact.assign_attributes(api_params)
    set_contact_params
    if @contact.save
      render status: 200, text: 'Contact was successfully updated.'
    else
      render status: 500, text: @contact.errors.full_messages.to_sentence
    end
  end

  def new_address
    contact = Contact.find(params[:contact_id])
    @address = contact.build_address
    @address.assign_attributes(address_params)

    if @address.save
      render status: 200, text: 'Address was successfully created.'
    else
      render status: 500, text: @address.errors.full_messages.to_sentence
    end
  end

  def edit_address
    contact = Contact.find(params[:contact_id])
    @address = contact.address
    @address.assign_attributes(address_params)

    if @address.save
      render status: 200, text: 'Address was successfully updated.'
    else
      render status: 500, text: @address.errors.full_messages.to_sentence
    end
  end

  private

  def api_params
    params.permit(:begin, :end, :search, :column, :id, :honorific, :first_name, :last_name, :title, :company, :phone, :fax, :website,
                  :email, :date_added, :date_last_edited, :note_content, :venue_name, :contact_type_name)
  end

  def address_params
    params.permit(:contact_id, :street, :street2, :city, :state, :country, :postal_code)
  end

  def set_contact_params
    if api_params[:date_added].present?
      @contact.date_added = Date.strptime(api_params[:date_added], '%m-%d-%Y')
    end
    if api_params[:date_last_edited].present?
      @contact.date_last_edited = Date.strptime(api_params[:date_last_edited], '%m-%d-%Y')
    end
    if api_params[:note_content].present?
      if @contact.note
        @contact.note.update_attributes(note: api_params[:note_content])
      else
        @note = Note.create(note: api_params[:note_content])
        @contact.note = @note
      end
    end
    if api_params[:venue_name].present?
      @venue = @contact.venues.where(venue_name: api_params[:venue_name]).first_or_create
      @venue.address.present? ? @venue.address : @venue.build_address
      @venue.save
    end
    if api_params[:contact_type_name].present?
      @contact_type = ContactType.where(contact_type: api_params[:contact_type_name]).first_or_create
      @contact_type.save
      @contact.contact_type = @contact_type
    end
  end
end
