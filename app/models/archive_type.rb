# == Schema Information
#
# Table name: archive_types
#
#  id           :integer          not null, primary key
#  archive_type :string(255)
#  created_at   :datetime
#  updated_at   :datetime
#

class ArchiveType < ActiveRecord::Base
  has_many :archives
end
