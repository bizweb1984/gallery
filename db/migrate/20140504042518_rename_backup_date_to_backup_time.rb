class RenameBackupDateToBackupTime < ActiveRecord::Migration
  def change
    rename_column :backups, :backup_date, :backup_time
  end
end
