# == Schema Information
#
# Table name: exhibition_works
#
#  id            :integer          not null, primary key
#  exhibition_id :integer
#  work_id       :integer
#  created_at    :datetime
#  updated_at    :datetime
#  position      :integer
#

require 'test_helper'

class ExhibitionWorkTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
