class CreateAchiveTypes < ActiveRecord::Migration
  def change
    create_table :achive_types do |t|
      t.string :archive_type

      t.timestamps
    end
  end
end
