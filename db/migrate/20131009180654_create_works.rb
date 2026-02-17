class CreateWorks < ActiveRecord::Migration
  def change
    create_table :works do |t|
      t.string :title
      t.date :date
      t.integer :note_id
      t.integer :current_owner_id
      t.integer :media_type
      t.string :height
      t.string :width
      t.text :dimention_notes
      t.string :inventory_number
      t.string :bin
      t.string :signed
      t.string :tags
      t.string :condition
      t.string :estate_number
      t.string :mckee_number
      t.string :status
      t.boolean :is_edition
      t.string :inscription
      t.string :raisonne_number
      t.integer :exerpt_id
      t.integer :file_id

      t.timestamps
    end
  end
end
