require 'test_helper'

class ProvenancesControllerTest < ActionController::TestCase
  setup do
    @provenance = provenances(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:provenances)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create provenance" do
    assert_difference('Provenance.count') do
      post :create, provenance: { date_acquired: @provenance.date_acquired, date_transfered: @provenance.date_transfered, edition_id: @provenance.edition_id, note_id: @provenance.note_id, owner_id: @provenance.owner_id, work_id: @provenance.work_id }
    end

    assert_redirected_to provenance_path(assigns(:provenance))
  end

  test "should show provenance" do
    get :show, id: @provenance
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @provenance
    assert_response :success
  end

  test "should update provenance" do
    patch :update, id: @provenance, provenance: { date_acquired: @provenance.date_acquired, date_transfered: @provenance.date_transfered, edition_id: @provenance.edition_id, note_id: @provenance.note_id, owner_id: @provenance.owner_id, work_id: @provenance.work_id }
    assert_redirected_to provenance_path(assigns(:provenance))
  end

  test "should destroy provenance" do
    assert_difference('Provenance.count', -1) do
      delete :destroy, id: @provenance
    end

    assert_redirected_to provenances_path
  end
end
