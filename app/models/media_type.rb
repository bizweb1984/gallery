# == Schema Information
#
# Table name: media_types
#
#  id         :integer          not null, primary key
#  media_type :string(255)
#  created_at :datetime
#  updated_at :datetime
#

class MediaType < ActiveRecord::Base
  has_many :works
  has_many :archives

  def self.painting
    where(media_type: 'Painting').first
  end
end
