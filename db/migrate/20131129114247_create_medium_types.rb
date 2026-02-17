class CreateMediumTypes < ActiveRecord::Migration
  def change
    create_table :medium_types do |t|
      t.string :medium_type

      t.timestamps
    end
  end
end
