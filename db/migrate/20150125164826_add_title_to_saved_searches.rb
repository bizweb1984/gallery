class AddTitleToSavedSearches < ActiveRecord::Migration
  def change
    add_column :saved_searches, :title, :string
  end
end
