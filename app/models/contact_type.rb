# == Schema Information
#
# Table name: contact_types
#
#  id           :integer          not null, primary key
#  contact_type :string(255)
#  created_at   :datetime
#  updated_at   :datetime
#

class ContactType < ActiveRecord::Base
  has_many :contacts

  def self.search_contact_type(term)
    where(["contact_type like ?", '%'+term+'%']).limit(10)
  end
end
