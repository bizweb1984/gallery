class CreateArchives < ActiveRecord::Migration
  def change
    create_table :archives do |t|
      t.string :title
      t.string :file_url
      t.date :item_date
      t.integer :contact_id
      t.string :credit_line
      t.string :source
      t.string :media_type

      t.timestamps
    end
  end
end
