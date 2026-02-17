# == Schema Information
#
# Table name: medium_types
#
#  id          :integer          not null, primary key
#  medium_type :string(255)
#  created_at  :datetime
#  updated_at  :datetime
#

class MediumType < ActiveRecord::Base
  has_many :works
  has_many :archives

  def self.search(query)
    where('medium_type LIKE ?', "%#{query}%").pluck(:id).uniq
  end
end
