class AddMediaTypeIdToArchives < ActiveRecord::Migration
  def change
    add_column :archives, :media_type_id, :integer
    remove_column :archives, :media_type, :string
  end
end
