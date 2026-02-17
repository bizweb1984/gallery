require 'test_helper'

class ExcerptsControllerTest < ActionController::TestCase
  setup do
    @excerpt = excerpts(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:excerpts)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create excerpt" do
    assert_difference('Excerpt.count') do
      post :create, excerpt: { excerpt: @excerpt.excerpt }
    end

    assert_redirected_to excerpt_path(assigns(:excerpt))
  end

  test "should show excerpt" do
    get :show, id: @excerpt
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @excerpt
    assert_response :success
  end

  test "should update excerpt" do
    patch :update, id: @excerpt, excerpt: { excerpt: @excerpt.excerpt }
    assert_redirected_to excerpt_path(assigns(:excerpt))
  end

  test "should destroy excerpt" do
    assert_difference('Excerpt.count', -1) do
      delete :destroy, id: @excerpt
    end

    assert_redirected_to excerpts_path
  end
end
