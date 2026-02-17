class ChangeTypeToContactTypeIdOnContacts < ActiveRecord::Migration
  def change
    remove_column :contacts, :type, :string
    add_column :contacts, :contact_type_id, :integer
  end
end
