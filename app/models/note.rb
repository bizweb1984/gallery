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

class Note < ActiveRecord::Base
  belongs_to :notable, polymorphic: true
  validate :note, presence: true

  has_many :attachments, as: :attachable
end
