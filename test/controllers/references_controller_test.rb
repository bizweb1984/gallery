require 'test_helper'

class ReferencesControllerTest < ActionController::TestCase
  setup do
    @reference = references(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:references)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create reference" do
    assert_difference('Reference.count') do
      post :create, reference: { author_id: @reference.author_id, edition: @reference.edition, entity_id: @reference.entity_id, excerpt_id: @reference.excerpt_id, note_id: @reference.note_id, pages: @reference.pages, part: @reference.part, publish_date: @reference.publish_date, reference: @reference.reference, type_id: @reference.type_id, volume: @reference.volume, work_id: @reference.work_id }
    end

    assert_redirected_to reference_path(assigns(:reference))
  end

  test "should show reference" do
    get :show, id: @reference
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @reference
    assert_response :success
  end

  test "should update reference" do
    patch :update, id: @reference, reference: { author_id: @reference.author_id, edition: @reference.edition, entity_id: @reference.entity_id, excerpt_id: @reference.excerpt_id, note_id: @reference.note_id, pages: @reference.pages, part: @reference.part, publish_date: @reference.publish_date, reference: @reference.reference, type_id: @reference.type_id, volume: @reference.volume, work_id: @reference.work_id }
    assert_redirected_to reference_path(assigns(:reference))
  end

  test "should destroy reference" do
    assert_difference('Reference.count', -1) do
      delete :destroy, id: @reference
    end

    assert_redirected_to references_path
  end
end
