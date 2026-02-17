class CreateAchives < ActiveRecord::Migration
  def change
    create_table :achives do |t|
      t.string :title
      t.string :file_url
      t.date :item_date
      t.integer :contact_id
      t.integer :note_id
      t.string :credit_line
      t.string :source
      t.string :media_type

      t.timestamps
    end
  end
end
