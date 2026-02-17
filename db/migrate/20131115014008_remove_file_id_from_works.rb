class RemoveFileIdFromWorks < ActiveRecord::Migration
  def change
    remove_column :works, :file_id, :integer
  end
end
