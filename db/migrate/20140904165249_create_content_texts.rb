class CreateContentTexts < ActiveRecord::Migration
  def change
    create_table :content_texts do |t|
      t.string :title
      t.text :content
      t.string :page_type

      t.timestamps
    end
  end
end
