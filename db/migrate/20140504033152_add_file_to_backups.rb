class AddFileToBackups < ActiveRecord::Migration
  def change
    add_column :backups, :file, :string
  end
end
