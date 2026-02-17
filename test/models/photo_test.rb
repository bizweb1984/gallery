# == Schema Information
#
# Table name: photos
#
#  id               :integer          not null, primary key
#  photo            :string(255)
#  photoable_type   :string(255)
#  photoable_id     :integer
#  created_at       :datetime
#  updated_at       :datetime
#  is_viewable      :boolean          default(FALSE)
#  position         :integer
#  is_zoom_on       :boolean          default(FALSE)
#  is_default       :boolean          default(FALSE)
#  is_locked        :boolean          default(FALSE)
#  zoom_tile_source :string(255)
#

require 'test_helper'

class PhotoTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
