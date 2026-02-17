class CreateOwners < ActiveRecord::Migration
  def change
    create_table :owners do |t|
      t.integer :contact_id
      t.integer :note_id

      t.timestamps
    end
  end
end
