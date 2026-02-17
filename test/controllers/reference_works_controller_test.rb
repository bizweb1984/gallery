require 'test_helper'

class ReferenceWorksControllerTest < ActionController::TestCase
  setup do
    @reference_work = reference_works(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:reference_works)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create reference_work" do
    assert_difference('ReferenceWork.count') do
      post :create, reference_work: { reference_id: @reference_work.reference_id, work_id: @reference_work.work_id }
    end

    assert_redirected_to reference_work_path(assigns(:reference_work))
  end

  test "should show reference_work" do
    get :show, id: @reference_work
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @reference_work
    assert_response :success
  end

  test "should update reference_work" do
    patch :update, id: @reference_work, reference_work: { reference_id: @reference_work.reference_id, work_id: @reference_work.work_id }
    assert_redirected_to reference_work_path(assigns(:reference_work))
  end

  test "should destroy reference_work" do
    assert_difference('ReferenceWork.count', -1) do
      delete :destroy, id: @reference_work
    end

    assert_redirected_to reference_works_path
  end
end
