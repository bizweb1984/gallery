# == Schema Information
#
# Table name: inventory_locations
#
#  id               :integer          not null, primary key
#  name             :string(255)
#  description      :string(255)
#  last_inventoried :datetime
#  created_at       :datetime
#  updated_at       :datetime
#

class InventoryLocation < ActiveRecord::Base
  has_one :note, :as => :notable

  has_many :inventories
  has_many :history_changes, -> { where(:history_type => "InventoryLocation") }, :foreign_key => :history_id

  accepts_nested_attributes_for :note

  alias_attribute :title, :name

  attr_writer :last_inventoried_date, :last_inventoried_time

  validates :name, :presence => true

  def last_inventoried_date
    last_inventoried.strftime("%m-%d-%y") if last_inventoried.present?
  end 

  def last_inventoried_time
    last_inventoried.strftime("%I:%M%p") if last_inventoried.present?
  end

  def self.search_inventory_location(term)
    where(["name like ?", '%'+term+'%']).limit(10)
  end
end
