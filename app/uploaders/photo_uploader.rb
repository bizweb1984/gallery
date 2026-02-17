# encoding: utf-8

class PhotoUploader < CarrierWave::Uploader::Base

  # Include RMagick or MiniMagick support:
  # include CarrierWave::RMagick
  include CarrierWave::MiniMagick

  # Choose what kind of storage to use for this uploader:
  if Rails.env.production? || Rails.env.staging?
    storage :aws
  else
    storage :file
  end


  # Override the directory where uploaded files will be stored.
  # This is a sensible default for uploaders that are meant to be mounted:
  def store_dir
    "uploads/#{model.photoable.class.to_s.underscore}/#{model.created_at.strftime('%Y%m%d')}/#{model.photoable.id}"
  end

  # Provide a default URL as a default if there hasn't been a file uploaded:
  # def default_url
  #   # For Rails 3.1+ asset pipeline compatibility:
  #   # ActionController::Base.helpers.asset_path("fallback/" + [version_name, "default.png"].compact.join('_'))
  #
  #   "/images/fallback/" + [version_name, "default.png"].compact.join('_')
  # end

  # Process files as they are uploaded:
  # process :scale => [200, 300]
  #
  # def scale(width, height)
  #   # do something
  # end

  # Create different versions of your uploaded files:
  version :thumb do
    process :resize_and_pad => [150, 150, "#ffffff"]
  end

  version :normal do
    process :resize_to_limit => [1920, 1920]
  end

  version :scrapbook1 do
    process :resize_to_fill => [120, 120]
  end

  version :scrapbook2 do
    process :resize_to_fill => [240, 240]
  end

  version :scrapbook3 do
    process :resize_to_fill => [480, 480]
  end

  version :scrapbook11 do
    process :resize_to_fill => [120, 120]
  end

  version :scrapbook12 do
    process :resize_to_fill => [120, 240]
  end

  version :scrapbook13 do
    process :resize_to_fill => [120, 360]
  end

  version :scrapbook21 do
    process :resize_to_fill => [240, 120]
  end

  version :scrapbook22 do
    process :resize_to_fill => [240, 240]
  end

  version :scrapbook23 do
    process :resize_to_fill => [240, 360]
  end

  version :scrapbook31 do
    process :resize_to_fill => [360, 120]
  end

  version :scrapbook32 do
    process :resize_to_fill => [360, 240]
  end

  version :scrapbook33 do
    process :resize_to_fill => [360, 360]
  end

  version :slideshow do
    process :resize_to_limit => [640, 480]
  end

  version :thumb2 do
    process :resize_to_limit => [218, 218]
  end

  # Add a white list of extensions which are allowed to be uploaded.
  # For images you might use something like this:
  def extension_white_list
    %w(jpg jpeg gif png)
  end

  # Override the filename of the uploaded files:
  # Avoid using model.id or version_name here, see uploader/store.rb for details.
  # def filename
  #   "something.jpg" if original_filename
  # end
  def filename
    if model.photoable.class.to_s == "Work"
      "#{model.photoable.cr_number}-#{timestamp}.#{file.extension}" if original_filename.present?
    else
      super
    end
  end

  protected
  def timestamp
    var = :"@#{mounted_as}_timestamp"
    model.instance_variable_get(var) or model.instance_variable_set(var, Time.now.to_i)
  end

end
