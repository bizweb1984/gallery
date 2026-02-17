# == Schema Information
#
# Table name: backups
#
#  id          :integer          not null, primary key
#  backup_time :datetime
#  created_at  :datetime
#  updated_at  :datetime
#  file        :string(255)
#

class Backup < ActiveRecord::Base
  mount_uploader :file, BackupUploader
  attr_accessor :s3_url

  def self.make_backup
    backup = self.new
    backup.backup_time = Time.now

    connection = ActiveRecord::Base.connection_config
    file_name  = "#{Dir.tmpdir}/#{backup.backup_time.to_i}.sql"
    `mysqldump -l -u #{connection[:username]} -p#{connection[:password]} --opt #{connection[:database]} > #{file_name}`
    backup.file = File.open(file_name)
    backup.save
    return backup
  end

  def restore_backup
    connection = ActiveRecord::Base.connection_config
    self.file.cache_stored_file!
    if self.file.cache_name.match(/bz2/)
      `bzip2 -dc #{Rails.root}/public/#{self.file.cache_dir}/#{self.file.cache_name} | mysql -u #{connection[:username]} -p#{connection[:password]} #{connection[:database]}`
    else
      `mysql -u #{connection[:username]} -p#{connection[:password]} #{connection[:database]} < #{Rails.root}/public/#{self.file.cache_dir}/#{self.file.cache_name}`
    end
    `cd #{Rails.root} && bundle exec rake db:migrate RAILS_ENV=#{Rails.env}`
  end

  def restore_backup_from_file(file_path)
    connection = ActiveRecord::Base.connection_config
    if file_path.match(/bz2/)
      `bzip2 -dc #{file_path} | mysql -u #{connection[:username]} -p#{connection[:password]} #{connection[:database]}`
    else
      `mysql -u #{connection[:username]} -p#{connection[:password]} #{connection[:database]} < #{file_path}`
    end
     ActiveRecord::Migrator.migrate "db/migrate"
  end

  def s3_url
    if Rails.env.development?
      self.file.url
    else
      self.file.url.gsub("https://", "s3://").gsub(".s3.amazonaws.com", "")
    end
  end
end
