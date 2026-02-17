class RemoveTagsFromWorks < ActiveRecord::Migration
  def change
    remove_column :works, :tags, :string
  end
end
