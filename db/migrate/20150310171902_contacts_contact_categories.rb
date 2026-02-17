class ContactsContactCategories < ActiveRecord::Migration
  def change
    create_table :contacts_contact_categories do |t|
      t.integer :contact_id
      t.integer :contact_category_id

      t.timestamps
    end
  end
end
