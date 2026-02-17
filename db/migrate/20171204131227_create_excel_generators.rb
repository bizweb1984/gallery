class CreateExcelGenerators < ActiveRecord::Migration
  def change
    create_table :excel_generators do |t|
      t.integer :status, default: 0
      t.text :processed_columns
      t.string :file
      t.timestamps
    end
  end
end
