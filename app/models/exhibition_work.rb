# == Schema Information
#
# Table name: exhibition_works
#
#  id            :integer          not null, primary key
#  exhibition_id :integer
#  work_id       :integer
#  created_at    :datetime
#  updated_at    :datetime
#  position      :integer
#

class ExhibitionWork < ActiveRecord::Base
  belongs_to :exhibition
  belongs_to :work
  has_one :note, as: :notable

  validates :exhibition_id, uniqueness: { scope: :work_id,
                                          message: 'can only added one time' }

  acts_as_list scope: :exhibition_id

  accepts_nested_attributes_for :note
end
