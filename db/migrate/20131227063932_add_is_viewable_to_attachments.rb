class AddIsViewableToAttachments < ActiveRecord::Migration
  def change
    add_column :attachments, :is_viewable, :boolean, :default => false
  end
end
