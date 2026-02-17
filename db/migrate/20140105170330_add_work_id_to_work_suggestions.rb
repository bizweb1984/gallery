class AddWorkIdToWorkSuggestions < ActiveRecord::Migration
  def change
    add_column :work_suggestions, :work_id, :integer
  end
end
