class AddSavedSearchIdToExcelGenerators < ActiveRecord::Migration
  def change
    add_column :excel_generators, :saved_search_id, :integer
  end
end
