class CreateBackups < ActiveRecord::Migration
  def change
    create_table :backups do |t|
      t.datetime :backup_date

      t.timestamps
    end
  end
end
