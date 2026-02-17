# == Schema Information
#
# Table name: bibliography_works
#
#  id              :integer          not null, primary key
#  work_id         :integer
#  bibliography_id :integer
#  created_at      :datetime
#  updated_at      :datetime
#  position        :integer
#

class BibliographyWork < ActiveRecord::Base
  belongs_to :bibliography
  belongs_to :work
  has_one :note, as: :notable

  acts_as_list scope: :bibliography_id

  accepts_nested_attributes_for :note
end
