require 'test_helper'

class ReferenceTypesControllerTest < ActionController::TestCase
  setup do
    @reference_type = reference_types(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:reference_types)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create reference_type" do
    assert_difference('ReferenceType.count') do
      post :create, reference_type: { reference_type: @reference_type.reference_type }
    end

    assert_redirected_to reference_type_path(assigns(:reference_type))
  end

  test "should show reference_type" do
    get :show, id: @reference_type
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @reference_type
    assert_response :success
  end

  test "should update reference_type" do
    patch :update, id: @reference_type, reference_type: { reference_type: @reference_type.reference_type }
    assert_redirected_to reference_type_path(assigns(:reference_type))
  end

  test "should destroy reference_type" do
    assert_difference('ReferenceType.count', -1) do
      delete :destroy, id: @reference_type
    end

    assert_redirected_to reference_types_path
  end
end
