class RemoveAddressIdFromContacts < ActiveRecord::Migration
  def change
    remove_column :contacts, :address_id, :integer
  end
end
