# == Schema Information
#
# Table name: work_sort_weights
#
#  id      :integer          not null, primary key
#  work_id :integer          not null
#  weight  :integer
#

class WorkSortWeight < ActiveRecord::Base
  belongs_to :work
end
