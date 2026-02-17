class RemoveWorkIdFromInventoriesAndAddInventoryIdToWorks < ActiveRecord::Migration
  def change
    remove_column :inventories, :work_id
    add_column :works, :inventory_id, :integer
  end
end
