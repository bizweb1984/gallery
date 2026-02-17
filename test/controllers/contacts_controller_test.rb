require 'test_helper'

class ContactsControllerTest < ActionController::TestCase
  setup do
    @contact = contacts(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:contacts)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create contact" do
    assert_difference('Contact.count') do
      post :create, contact: { address_id: @contact.address_id, company: @contact.company, email: @contact.email, fax: @contact.fax, first_name: @contact.first_name, honorific: @contact.honorific, last_name: @contact.last_name, note_id: @contact.note_id, phone: @contact.phone, social: @contact.social, title: @contact.title, type: @contact.type, website: @contact.website }
    end

    assert_redirected_to contact_path(assigns(:contact))
  end

  test "should show contact" do
    get :show, id: @contact
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @contact
    assert_response :success
  end

  test "should update contact" do
    patch :update, id: @contact, contact: { address_id: @contact.address_id, company: @contact.company, email: @contact.email, fax: @contact.fax, first_name: @contact.first_name, honorific: @contact.honorific, last_name: @contact.last_name, note_id: @contact.note_id, phone: @contact.phone, social: @contact.social, title: @contact.title, type: @contact.type, website: @contact.website }
    assert_redirected_to contact_path(assigns(:contact))
  end

  test "should destroy contact" do
    assert_difference('Contact.count', -1) do
      delete :destroy, id: @contact
    end

    assert_redirected_to contacts_path
  end
end
