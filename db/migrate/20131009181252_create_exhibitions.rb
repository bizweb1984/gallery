class CreateExhibitions < ActiveRecord::Migration
  def change
    create_table :exhibitions do |t|
      t.string :exhibition_title
      t.text :description
      t.integer :contact_id
      t.integer :note_id
      t.integer :exerpt_id
      t.boolean :group_show

      t.timestamps
    end
  end
end
