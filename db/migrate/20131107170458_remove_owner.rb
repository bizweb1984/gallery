class RemoveOwner < ActiveRecord::Migration
  def up
    drop_table :owners
    remove_column :provenances, :owner_id
    add_column :provenances, :contact_id, :integer
  end

  def down
    remove_column :provenances, :contact_id
    add_column :provenances, :owner_id, :integer
    create_table :owners do |t|
      t.integer :contact_id
      t.integer :note_id

      t.timestamps
    end
  end
end
