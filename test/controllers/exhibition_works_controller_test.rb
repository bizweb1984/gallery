require 'test_helper'

class ExhibitionWorksControllerTest < ActionController::TestCase
  setup do
    @exhibition_work = exhibition_works(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:exhibition_works)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create exhibition_work" do
    assert_difference('ExhibitionWork.count') do
      post :create, exhibition_work: { exhibition_id: @exhibition_work.exhibition_id, work_id: @exhibition_work.work_id }
    end

    assert_redirected_to exhibition_work_path(assigns(:exhibition_work))
  end

  test "should show exhibition_work" do
    get :show, id: @exhibition_work
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @exhibition_work
    assert_response :success
  end

  test "should update exhibition_work" do
    patch :update, id: @exhibition_work, exhibition_work: { exhibition_id: @exhibition_work.exhibition_id, work_id: @exhibition_work.work_id }
    assert_redirected_to exhibition_work_path(assigns(:exhibition_work))
  end

  test "should destroy exhibition_work" do
    assert_difference('ExhibitionWork.count', -1) do
      delete :destroy, id: @exhibition_work
    end

    assert_redirected_to exhibition_works_path
  end
end
