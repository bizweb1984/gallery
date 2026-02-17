# == Schema Information
#
# Table name: slideshows
#
#  id              :integer          not null, primary key
#  caption         :string(255)
#  sourceable_id   :integer
#  position        :integer
#  created_at      :datetime
#  updated_at      :datetime
#  place           :integer          default(0)
#  delay_time      :integer
#  transition_time :integer
#  sourceable_type :string(255)
#  width           :integer          default(1)
#  height          :integer          default(1)
#  data_row        :integer          default(1)
#  data_col        :integer          default(1)
#

class Slideshow < ActiveRecord::Base
  belongs_to :sourceable, polymorphic: true

  validates :caption, presence: true
  validates :sourceable, presence: true

  alias_attribute :title, :caption

  acts_as_list scope: [:place]

  enum place: [
      :home, :works, :selected_paintings,
      :selected_drawings, :timeline, :scrapbook,
      :litographs, :murals
  ]

  def self.sorted
    order('position asc')
  end

  def transition_time
    read_attribute(:transition_time) || 5000
  end

  def delay_time
    read_attribute(:delay_time) || 300
  end
end