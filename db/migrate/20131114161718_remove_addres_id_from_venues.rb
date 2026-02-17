class RemoveAddresIdFromVenues < ActiveRecord::Migration
  def change
    remove_column :venues, :addres_id, :integer
  end
end
