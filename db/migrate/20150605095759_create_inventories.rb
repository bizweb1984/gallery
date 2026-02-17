class CreateInventories < ActiveRecord::Migration
  def change
    create_table :inventories do |t|
      t.datetime  :inventory_timestamp
      t.string    :code_string
      t.integer   :user_id
      t.integer   :work_id
      t.integer   :inventory_location_id

      t.timestamps
    end
  end
end
