# == Schema Information
#
# Table name: notes
#
#  id           :integer          not null, primary key
#  note         :text
#  created_at   :datetime
#  updated_at   :datetime
#  notable_id   :integer
#  notable_type :string(255)
#

require 'test_helper'

class NoteTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
