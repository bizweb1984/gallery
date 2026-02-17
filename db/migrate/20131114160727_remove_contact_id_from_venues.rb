class RemoveContactIdFromVenues < ActiveRecord::Migration
  def change
    remove_column :venues, :contact_id, :integer
  end
end
