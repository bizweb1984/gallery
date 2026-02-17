class CreateSlideshows < ActiveRecord::Migration
  def change
    create_table :slideshows do |t|
      t.string :caption
      t.string :location
      t.integer :work_id
      t.integer :position

      t.timestamps
    end
  end
end
