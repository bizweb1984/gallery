require 'test_helper'

class ArchivesControllerTest < ActionController::TestCase
  setup do
    @archive = archives(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:archives)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create archive" do
    assert_difference('Archive.count') do
      post :create, archive: { contact_id: @archive.contact_id, credit_line: @archive.credit_line, file_url: @archive.file_url, item_date: @archive.item_date, media_type: @archive.media_type, note_id: @archive.note_id, source: @archive.source, title: @archive.title }
    end

    assert_redirected_to archive_path(assigns(:archive))
  end

  test "should show archive" do
    get :show, id: @archive
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @archive
    assert_response :success
  end

  test "should update archive" do
    patch :update, id: @archive, archive: { contact_id: @archive.contact_id, credit_line: @archive.credit_line, file_url: @archive.file_url, item_date: @archive.item_date, media_type: @archive.media_type, note_id: @archive.note_id, source: @archive.source, title: @archive.title }
    assert_redirected_to archive_path(assigns(:archive))
  end

  test "should destroy archive" do
    assert_difference('Archive.count', -1) do
      delete :destroy, id: @archive
    end

    assert_redirected_to archives_path
  end
end
