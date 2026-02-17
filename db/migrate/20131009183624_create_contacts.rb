class CreateContacts < ActiveRecord::Migration
  def change
    create_table :contacts do |t|
      t.string :honorific
      t.string :first_name
      t.string :last_name
      t.string :title
      t.string :company
      t.string :phone
      t.string :fax
      t.string :website
      t.string :social
      t.string :email
      t.string :type
      t.integer :note_id
      t.integer :address_id

      t.timestamps
    end
  end
end
