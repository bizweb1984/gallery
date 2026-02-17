# == Schema Information
#
# Table name: inventories
#
#  id                    :integer          not null, primary key
#  inventory_timestamp   :datetime
#  user_id               :integer
#  inventory_location_id :integer
#  created_at            :datetime
#  updated_at            :datetime
#  inventoriable_id      :integer
#  inventoriable_type    :string(255)
#

class Inventory < ActiveRecord::Base
  belongs_to :inventory_location
  belongs_to :user
  belongs_to :inventoriable, :polymorphic => true

  has_one :note, :as => :notable

  accepts_nested_attributes_for :note

  attr_writer :inventory_date, :inventory_time

  validates :inventoriable, :presence => true
  validates :inventory_location_id, :presence => true

  def inventory_date
    return inventory_timestamp.strftime("%m-%d-%y") if inventory_timestamp.present?
    return ""
  end

  def inventory_time
    return inventory_timestamp.strftime("%I:%M%p") if inventory_timestamp.present?
    return ""
  end

  def inventory_datetime
    return inventory_timestamp.strftime("%B %d, %Y %I:%M %p") if inventory_timestamp.present?
    return ""
  end
end
