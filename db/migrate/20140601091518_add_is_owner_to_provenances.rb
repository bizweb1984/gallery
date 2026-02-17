class AddIsOwnerToProvenances < ActiveRecord::Migration
  def change
    add_column :provenances, :is_owner, :boolean, :default => false
  end
end
