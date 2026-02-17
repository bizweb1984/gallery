# == Schema Information
#
# Table name: publishers
#
#  id             :integer          not null, primary key
#  publisher_name :string(255)
#  created_at     :datetime
#  updated_at     :datetime
#  contact_id     :integer
#

require 'test_helper'

class PublisherTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
