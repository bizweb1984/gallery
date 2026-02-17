class AddInventoriableToInventoriesAndRemoveInventoryIdFromWorks < ActiveRecord::Migration
  def change
    add_column :inventories, :inventoriable_id, :integer
    add_column :inventories, :inventoriable_type, :string
    remove_column :works, :inventory_id
  end
end
