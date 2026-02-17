CarrierWave.configure do |config|
  config.aws_bucket = ENV['S3_BUCKET']
  config.aws_acl    = :public_read
  config.aws_authenticated_url_expiration = 60 * 60 * 24 * 365

  config.aws_credentials = {
    access_key_id:     ENV['S3_KEY'],
    secret_access_key: ENV['S3_SECRET'],
  }
  unless Rails.env.development?
    config.asset_host = ENV['CLOUDFRONT']
  end

  # if Rails.env.production?
  #   config.asset_host = 'https://d1sekz2p4hfohh.cloudfront.net'
  # elsif Rails.env.staging?
  #   config.asset_host = 'https://d1t8pommgpmf4k.cloudfront.net'
  # end
end
