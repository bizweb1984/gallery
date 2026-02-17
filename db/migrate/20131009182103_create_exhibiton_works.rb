class CreateExhibitonWorks < ActiveRecord::Migration
  def change
    create_table :exhibiton_works do |t|
      t.integer :exhibition_id
      t.integer :work_id

      t.timestamps
    end
  end
end
