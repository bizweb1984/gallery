class AddExcerptIdToWorks < ActiveRecord::Migration
  def change
    add_column :works, :excerpt_id, :integer
  end
end
