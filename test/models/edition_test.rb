# == Schema Information
#
# Table name: editions
#
#  id             :integer          not null, primary key
#  work_id        :integer
#  owner_id       :integer
#  edition_number :integer
#  editions       :integer
#  publisher_id   :integer
#  created_at     :datetime
#  updated_at     :datetime
#

require 'test_helper'

class EditionTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
