class CreatePhotos < ActiveRecord::Migration
  def change
    create_table :photos do |t|
      t.string :photo
      t.string :photoable_type
      t.integer :photoable_id

      t.timestamps
    end
  end
end
