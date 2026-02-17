require 'test_helper'

class ExhibitionVenuesControllerTest < ActionController::TestCase
  setup do
    @exhibition_venue = exhibition_venues(:one)
  end

  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:exhibition_venues)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create exhibition_venue" do
    assert_difference('ExhibitionVenue.count') do
      post :create, exhibition_venue: { closing_date: @exhibition_venue.closing_date, exhibition_id: @exhibition_venue.exhibition_id, opening_date: @exhibition_venue.opening_date, venue_id: @exhibition_venue.venue_id }
    end

    assert_redirected_to exhibition_venue_path(assigns(:exhibition_venue))
  end

  test "should show exhibition_venue" do
    get :show, id: @exhibition_venue
    assert_response :success
  end

  test "should get edit" do
    get :edit, id: @exhibition_venue
    assert_response :success
  end

  test "should update exhibition_venue" do
    patch :update, id: @exhibition_venue, exhibition_venue: { closing_date: @exhibition_venue.closing_date, exhibition_id: @exhibition_venue.exhibition_id, opening_date: @exhibition_venue.opening_date, venue_id: @exhibition_venue.venue_id }
    assert_redirected_to exhibition_venue_path(assigns(:exhibition_venue))
  end

  test "should destroy exhibition_venue" do
    assert_difference('ExhibitionVenue.count', -1) do
      delete :destroy, id: @exhibition_venue
    end

    assert_redirected_to exhibition_venues_path
  end
end
