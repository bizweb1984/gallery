# == Schema Information
#
# Table name: archival_photo_works
#
#  id                :integer          not null, primary key
#  work_id           :integer
#  archival_photo_id :integer
#  position          :integer
#  created_at        :datetime
#  updated_at        :datetime
#

class ArchivalPhotoWork < ActiveRecord::Base
  belongs_to :archival_photo
  belongs_to :work
  acts_as_list scope: :archival_photo_id
end
