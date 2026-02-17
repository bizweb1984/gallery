class RenameWorkChanges < ActiveRecord::Migration
  def change
    rename_table :work_changes, :history_changes
    rename_column :history_changes, :work_id, :history_id
    add_column :history_changes, :history_type, :string
  end
end
