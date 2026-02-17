class AddArchiveTypeIdToArchives < ActiveRecord::Migration
  def change
    add_column :archives, :archive_type_id, :integer
  end
end
