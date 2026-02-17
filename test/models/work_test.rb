# == Schema Information
#
# Table name: works
#
#  id                  :integer          not null, primary key
#  title               :string(255)
#  date                :date
#  height              :float(24)
#  width               :float(24)
#  dimention_notes     :text
#  art_id              :integer
#  bin                 :string(255)
#  signed              :text
#  condition           :string(255)
#  estate_number       :string(255)
#  mckee_number        :string(255)
#  status              :string(255)
#  is_edition          :boolean
#  inscription         :string(255)
#  raisonne_number     :string(255)
#  created_at          :datetime
#  updated_at          :datetime
#  media_type_id       :integer
#  excerpt_id          :integer
#  last_known_location :string(255)
#  last_known_date     :date
#  medium_type_id      :integer
#  cr_number           :string(255)
#  location_note       :string(255)
#  gift_or_sale        :date
#  is_circa            :boolean
#  default_photo_id    :integer
#  circa_begin         :integer
#  circa_end           :integer
#  private_note        :text
#  is_hidden           :boolean          default(FALSE)
#  old_cr              :string(255)
#

require 'test_helper'

class WorkTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
