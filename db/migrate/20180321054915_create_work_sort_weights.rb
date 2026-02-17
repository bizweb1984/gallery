class CreateWorkSortWeights < ActiveRecord::Migration
  def change
    create_table :work_sort_weights do |t|
      t.integer :work_id, null: false, index: true
      t.integer :weight, limit: 1
    end

  end
end
