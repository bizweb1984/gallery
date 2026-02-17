class Admin::BackupsController < AdminController
  before_action :get_backup, only: [:destroy, :restore]
  load_and_authorize_resource

  def index
    @backups_grid = initialize_grid(Backup, order: 'backups.backup_time', order_direction: 'desc')
  end

  def create
    backup = Backup.make_backup
    if backup
      flash['notice'] = "A backup was successfully created and uploaded to S3 with the file name \"#{backup.s3_url}\""
    else
      flash['error'] = "Couldn't create a backup"
    end
    redirect_to admin_backups_url
  end

  def destroy
    if @backup.destroy
      flash['notice'] = 'Successfully deleted the backup'
    else
      flash['error'] = "Couldn't delete the backup"
    end
    redirect_to admin_backups_url
  end

  def restore
    if @backup.restore_backup
      flash['notice'] = 'Successfully restored the backup'
    else
      flash['error'] = "Couldn't restore the backup"
    end
    redirect_to admin_backups_url
  end

  def upload
    uploaded_io = params[:upload_file]
    @backup = Backup.new
    file_path = Rails.root.join('public', 'uploads', uploaded_io.original_filename).to_s
    File.open(file_path, 'wb') { |file| file.write(uploaded_io.read) }
    if @backup.restore_backup_from_file(file_path)
      flash['notice'] = 'Successfully restored the backup'
    else
      flash['error'] = "Couldn't restore the backup"
    end
    redirect_to admin_backups_url
  end

  private

  def get_backup
    @backup = Backup.find(params[:id])
  end
end
