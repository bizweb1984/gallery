class AddIsClosedToVenues < ActiveRecord::Migration
  def change
    add_column :venues, :is_closed, :boolean
  end
end
