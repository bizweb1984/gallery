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

class Publisher < ActiveRecord::Base
  belongs_to :contact
  has_many :editions
  has_many :bibliographies, :foreign_key => :entity_id

  accepts_nested_attributes_for :contact
  validate :contact, :presence => true

  alias_attribute(:name_only, :publisher_name)

  def self.search_publisher(term)
    where(["publisher_name like ?", '%'+term+'%'])
  end
end
