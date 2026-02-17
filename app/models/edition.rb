# == Schema Information
#
# Table name: editions
#
#  id             :integer          not null, primary key
#  work_id        :integer
#  owner_id       :integer
#  edition_number :integer
#  editions       :integer
#  publisher_id   :integer
#  created_at     :datetime
#  updated_at     :datetime
#

class Edition < ActiveRecord::Base

  belongs_to :work
  belongs_to :publisher
  belongs_to :contact

  has_many :provenances
end
