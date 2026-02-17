# == Schema Information
#
# Table name: photos
#
#  id               :integer          not null, primary key
#  photo            :string(255)
#  photoable_type   :string(255)
#  photoable_id     :integer
#  created_at       :datetime
#  updated_at       :datetime
#  is_viewable      :boolean          default(FALSE)
#  position         :integer
#  is_zoom_on       :boolean          default(FALSE)
#  is_default       :boolean          default(FALSE)
#  is_locked        :boolean          default(FALSE)
#  zoom_tile_source :string(255)
#  thumb_position   :integer          default(0), not null
#

class Photo < ActiveRecord::Base
  include RankedModel
  ranks :thumb_position

  after_save :check_for_zoomable

  belongs_to :photoable, polymorphic: true

  acts_as_list scope: [:photoable_id, :photoable_type]

  validates :photo, presence: true

  mount_uploader :photo, PhotoUploader

  def self.unlock
    where('is_viewable IS NOT FALSE')
  end

  def self.zoomable
    where(is_zoom_on: true)
  end

  def self.phototype
    where(photoable_type: 'work').where(zoom_tile_source: [nil, ""])
  end

  def check_for_zoomable
    SlicerWorker.perform_async(id) if photo.present? && is_zoom_on? && zoom_tile_source.blank?

    true
  end
end
