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

class Archive < ActiveRecord::Base
  belongs_to :archive_type
  belongs_to :media_type
  belongs_to :medium_type

  has_one :note, :as => :notable

  has_many :attachments, :as => :attachable

  accepts_nested_attributes_for :note
  validate :note, :presence => true

end
