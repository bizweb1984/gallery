class CreateReferenceTypes < ActiveRecord::Migration
  def change
    create_table :reference_types do |t|
      t.string :reference_type

      t.timestamps
    end
  end
end
