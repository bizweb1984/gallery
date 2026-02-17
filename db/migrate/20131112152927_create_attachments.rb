class CreateAttachments < ActiveRecord::Migration
  def change
    create_table :attachments do |t|
      t.string :file_name
      t.string :attachable_type
      t.integer :attachable_id
      t.string :type
      t.string :file_number

      t.timestamps
    end
  end
end
