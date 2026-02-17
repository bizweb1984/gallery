class AddMediaTypeIdToWorks < ActiveRecord::Migration
  def change
    add_column :works, :media_type_id, :integer
    remove_column :works, :media_type, :string
  end
end
