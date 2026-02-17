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

class Attachment < ActiveRecord::Base
  belongs_to :attachable, polymorphic: true
  validates :file_name, presence: true

  mount_uploader :file_name, AttachmentUploader

  def self.downloadable
    where(is_viewable: true)
  end
end
