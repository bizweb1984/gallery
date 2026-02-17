namespace :dzi do
  desc 'make *.dzi file'
  task create_dzi: :environment do
    Photo.phototype.find_each do |photo|
      destination = 'tiles'
      if %w(staging production).include?(Rails.env)
        host = ENV['CLOUDFRONT']
        source = photo.photo_url
        storage = DZT::S3Storage.new(
            s3_acl: 'public-read-write',
            s3_bucket: ENV['S3_BUCKET'],
            s3_key: destination,
            aws_id: ENV['S3_KEY'],
            aws_secret: ENV['S3_SECRET'],
            region: ENV['S3_REGION'] || 'us-east-1'
        )
        storage_location = "#{host}/#{storage.storage_location}"
      else
        source = photo.photo.path
        storage = DZT::FileStorage.new(destination: destination)
        storage_location = "/#{destination}"
      end
      begin
        open(source) do |url_file|
          begin
            File.open(File.expand_path("#{Rails.root}/public/tempimage/#{File.basename(source)}"), "wb") do |f|
              f.write(url_file.read)
            end
          rescue IOError => e
            #some error occur, dir not writable etc.
          ensure
            identifier = photo.photo.file.filename.gsub('.' + photo.photo.file.extension, '')
            tiler = DZT::Tiler.new(
                source: File.expand_path("#{Rails.root}/public/tempimage/#{File.basename(source)}"),
                identifier: identifier,
                quality: 100,
                storage: storage
            )
            puts "slicing #{identifier} to #{storage_location}"
            tiler.slice! do |path|
              puts path
            end

            puts dzi_location = File.join(storage_location, "#{identifier}.dzi")
            photo.update_column(:zoom_tile_source, dzi_location)
            photo.update_column(:is_zoom_on, true)
            FileUtils.rm_rf(Dir["#{Rails.root}/public/tempimage/#{File.basename(source)}"])
          end
        end
      rescue OpenURI::HTTPError
      end
    end
  end
end
