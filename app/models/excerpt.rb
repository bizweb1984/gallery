# == Schema Information
#
# Table name: excerpts
#
#  id         :integer          not null, primary key
#  excerpt    :text
#  created_at :datetime
#  updated_at :datetime
#

class Excerpt < ActiveRecord::Base
  has_one :exhibition
  has_many :bibliographies
  has_many :works
end
