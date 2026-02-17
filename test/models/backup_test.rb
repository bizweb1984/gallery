# == Schema Information
#
# Table name: backups
#
#  id          :integer          not null, primary key
#  backup_time :datetime
#  created_at  :datetime
#  updated_at  :datetime
#  file        :string(255)
#

require 'test_helper'

class BackupTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
