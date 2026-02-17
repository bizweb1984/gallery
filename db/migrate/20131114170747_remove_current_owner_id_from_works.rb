class RemoveCurrentOwnerIdFromWorks < ActiveRecord::Migration
  def change
    remove_column :works, :current_owner_id, :integer
  end
end
