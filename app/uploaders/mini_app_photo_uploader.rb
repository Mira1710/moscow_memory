class MiniAppPhotoUploader < CarrierWave::Uploader::Base
  storage :file

  def root
    Rails.root.join("storage", "mini_app_photos")
  end

  def store_dir
    model.id.to_s
  end

  def extension_allowlist
    %w[jpg jpeg png webp]
  end

  def content_type_allowlist
    %r{\Aimage/(jpeg|png|webp)\z}
  end
end
