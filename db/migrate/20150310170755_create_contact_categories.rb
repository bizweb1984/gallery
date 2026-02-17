class CreateContactCategories < ActiveRecord::Migration
  def change
    create_table :contact_categories do |t|
      t.string :contact_category

      t.timestamps
    end
  end
end
