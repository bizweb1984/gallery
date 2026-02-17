class CreateSavedSearches < ActiveRecord::Migration
  def change
    create_table :saved_searches do |t|
      t.text :saved_search
      t.integer :saved_search_type

      t.timestamps
    end
  end
end
