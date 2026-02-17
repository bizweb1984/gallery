class CreateReferences < ActiveRecord::Migration
  def change
    create_table :references do |t|
      t.integer :work_id
      t.integer :entity_id
      t.string :reference
      t.integer :note_id
      t.integer :type_id
      t.integer :author_id
      t.date :publish_date
      t.string :volume
      t.string :part
      t.string :edition
      t.string :pages
      t.integer :excerpt_id

      t.timestamps
    end
  end
end
