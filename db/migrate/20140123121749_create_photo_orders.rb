class CreatePhotoOrders < ActiveRecord::Migration
  def change
    create_table :photo_orders do |t|
      t.integer :photo_id
      t.integer :order_number

      t.timestamps
    end
  end
end
