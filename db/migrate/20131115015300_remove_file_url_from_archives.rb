class RemoveFileUrlFromArchives < ActiveRecord::Migration
  def change
    remove_column :archives, :file_url, :string
  end
end
