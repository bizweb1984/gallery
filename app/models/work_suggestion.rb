# == Schema Information
#
# Table name: work_suggestions
#
#  id         :integer          not null, primary key
#  user_id    :integer
#  message    :text
#  created_at :datetime
#  updated_at :datetime
#  work_id    :integer
#

class WorkSuggestion < ActiveRecord::Base
  belongs_to :user
  belongs_to :work

  has_one :attachment, as: :attachable

  validates :message, presence: true
end
