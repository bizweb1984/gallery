class RemoveExerptIdFromWorks < ActiveRecord::Migration
  def change
    remove_column :works, :exerpt_id, :integer
  end
end
