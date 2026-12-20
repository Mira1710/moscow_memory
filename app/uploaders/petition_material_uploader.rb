class PetitionMaterialUploader < CarrierWave::Uploader::Base
  storage :file

  def root
    Rails.root.join("storage", Rails.env).to_s
  end

  def store_dir
    "petition_drafts/#{model.id}"
  end

  def cache_dir
    Rails.root.join("tmp/petition_materials", Rails.env).to_s
  end

  def extension_allowlist
    %w[jpg jpeg png webp pdf]
  end

  def content_type_allowlist
    %r{\A(image/(jpeg|png|webp)|application/pdf)\z}
  end
end
