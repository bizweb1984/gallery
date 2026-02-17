# == Schema Information
#
# Table name: exhibitions
#
#  id                     :integer          not null, primary key
#  exhibition_title       :string(255)
#  description            :text
#  excerpt_id             :integer
#  group_show             :boolean
#  created_at             :datetime
#  updated_at             :datetime
#  venue_id               :integer
#  opening_date           :date
#  closing_date           :date
#  cover_image_id         :integer
#  parent_id              :integer
#  is_exhibition_work     :boolean          default(FALSE)
#  exhibition_date_string :string(255)
#  is_hidden              :boolean          default(FALSE)
#  contact_id             :integer
#

require 'test_helper'

class ExhibitionTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
