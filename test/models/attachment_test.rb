# == Schema Information
#
# Table name: attachments
#
#  id              :integer          not null, primary key
#  file_name       :string(255)
#  attachable_type :string(255)
#  attachable_id   :integer
#  attachment_type :string(255)
#  file_number     :string(255)
#  created_at      :datetime
#  updated_at      :datetime
#  is_viewable     :boolean          default(FALSE)
#

require 'test_helper'

class AttachmentTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
