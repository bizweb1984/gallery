class AddDateAddedAndDateLastEditedToContacts < ActiveRecord::Migration
  def change
    add_column :contacts, :date_added, :date
    add_column :contacts, :date_last_edited, :date
  end
end
