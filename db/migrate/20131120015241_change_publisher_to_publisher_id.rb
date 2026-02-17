class ChangePublisherToPublisherId < ActiveRecord::Migration
  def up
    rename_column :editions, :publisher, :publisher_id
    change_column :editions, :publisher_id, :integer
  end
end
