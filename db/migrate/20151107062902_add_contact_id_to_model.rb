class AddContactIdToModel < ActiveRecord::Migration
  def change
    add_column :venues, :contact_id, :integer
    add_column :publishers, :contact_id, :integer
    add_column :exhibitions, :contact_id, :integer
    remove_column :contacts, :contactable_id, :integer
    remove_column :contacts, :contactable_type, :string
  end
end
