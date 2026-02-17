# == Schema Information
#
# Table name: archives
#
#  id              :integer          not null, primary key
#  title           :string(255)
#  item_date       :date
#  contact_id      :integer
#  credit_line     :string(255)
#  source          :string(255)
#  created_at      :datetime
#  updated_at      :datetime
#  archive_type_id :integer
#  media_type_id   :integer
#  medium_type_id  :integer
#

require 'test_helper'

class ArchiveTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
