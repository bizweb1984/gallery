class AddIndexToPhotosAndAttachments < ActiveRecord::Migration
  def change
    add_index :photos, [:photoable_type, :photoable_id]
    add_index :photos, [:photoable_id, :photoable_type]
    add_index :attachments, [:attachable_type, :attachable_id]
    add_index :attachments, [:attachable_id, :attachable_type]
    add_index :works, :default_photo_id
  end
end
