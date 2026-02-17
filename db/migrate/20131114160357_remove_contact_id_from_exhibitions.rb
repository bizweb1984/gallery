class RemoveContactIdFromExhibitions < ActiveRecord::Migration
  def change
    remove_column :exhibitions, :contact_id, :integer
  end
end
