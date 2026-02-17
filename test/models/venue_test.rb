# == Schema Information
#
# Table name: venues
#
#  id                   :integer          not null, primary key
#  venue_name           :string(255)
#  created_at           :datetime
#  updated_at           :datetime
#  parent_id            :integer
#  contact_id           :integer
#  is_public_collection :boolean
#  default_photo_id     :integer
#  is_closed            :boolean
#

require 'test_helper'

class VenueTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
