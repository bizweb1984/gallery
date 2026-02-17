# == Schema Information
#
# Table name: original_verbose_entries
#
#  id              :integer          not null, primary key
#  bibliography_id :integer
#  entry           :text
#  created_at      :datetime
#  updated_at      :datetime
#

class OriginalVerboseEntry < ActiveRecord::Base
  belongs_to :bibliography
  has_many :archives
end
