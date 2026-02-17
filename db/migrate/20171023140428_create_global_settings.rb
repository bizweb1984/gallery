class CreateGlobalSettings < ActiveRecord::Migration
  def change
    create_table :global_settings do |t|
      t.string :name
      t.string :title
      t.text :value

      t.timestamps
    end
    GlobalSetting.find_or_create_by(name: 'home', title: 'Show landing', value: true)
    GlobalSetting.find_or_create_by(name: 'register', title: 'Show register', value: true)
  end
end
