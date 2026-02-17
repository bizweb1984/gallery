class CreateInventoryLocations < ActiveRecord::Migration
  def change
    create_table :inventory_locations do |t|
      t.string    :name
      t.string    :description
      t.datetime  :last_inventoried

      t.timestamps
    end
  end
end
