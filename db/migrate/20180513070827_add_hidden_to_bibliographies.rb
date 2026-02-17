class AddHiddenToBibliographies < ActiveRecord::Migration
  def change
    add_column :bibliographies, :is_hidden, :boolean, default: false
  end
end
