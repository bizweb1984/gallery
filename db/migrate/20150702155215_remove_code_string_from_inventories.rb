class RemoveCodeStringFromInventories < ActiveRecord::Migration
  def change
    remove_column :inventories, :code_string
  end
end
