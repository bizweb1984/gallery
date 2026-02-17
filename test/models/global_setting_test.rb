# == Schema Information
#
# Table name: global_settings
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  title      :string(255)
#  value      :text
#  created_at :datetime
#  updated_at :datetime
#

require 'test_helper'

class GlobalSettingTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
