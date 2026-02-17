class AddCommentToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :comment, :text
  end
end
