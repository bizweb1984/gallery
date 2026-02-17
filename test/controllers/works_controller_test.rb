require 'test_helper'

class WorksControllerTest < ActionController::TestCase
  setup do
    @work = works(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:works)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create work" do
    assert_difference('Work.count') do
      post :create, work: { bin: @work.bin, condition: @work.condition, current_owner_id: @work.current_owner_id, date: @work.date, dimention_notes: @work.dimention_notes, estate_number: @work.estate_number, file_id: @work.file_id, height: @work.height, inscription: @work.inscription, inventory_number: @work.inventory_number, is_edition: @work.is_edition, mckee_number: @work.mckee_number, media_type: @work.media_type, note_id: @work.note_id, raisonne_number: @work.raisonne_number, signed: @work.signed, status: @work.status, tags: @work.tags, title: @work.title, width: @work.width }
    end

    assert_redirected_to work_path(assigns(:work))
  end

  test "should show work" do
    get :show, id: @work
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @work
    assert_response :success
  end

  test "should update work" do
    patch :update, id: @work, work: { bin: @work.bin, condition: @work.condition, current_owner_id: @work.current_owner_id, date: @work.date, dimention_notes: @work.dimention_notes, estate_number: @work.estate_number, file_id: @work.file_id, height: @work.height, inscription: @work.inscription, inventory_number: @work.inventory_number, is_edition: @work.is_edition, mckee_number: @work.mckee_number, media_type: @work.media_type, note_id: @work.note_id, raisonne_number: @work.raisonne_number, signed: @work.signed, status: @work.status, tags: @work.tags, title: @work.title, width: @work.width }
    assert_redirected_to work_path(assigns(:work))
  end

  test "should destroy work" do
    assert_difference('Work.count', -1) do
      delete :destroy, id: @work
    end

    assert_redirected_to works_path
  end
end
