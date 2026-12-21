module ContentHelper
  def content_detail(key)
    Article.find_by!(detail_key: key)
  end

  def content_cards(key)
    @content_card_groups ||= {}
    @content_card_groups[key] ||= ContentSection.find_by!(key: key).content_cards.includes(:article).to_a
  end

  def content_card_destination(card)
    article = card.article
    return story_path(article.slug) if %w[district vanished archive].include?(article.kind)
    return memory_map_path(mode: "routes", item: article.slug) if article.kind == "route"
    return memory_map_path(mode: "threatened", item: article.slug, view: "full") if article.kind == "petition"

    material_path(article.slug)
  end

  def content_card_image(item)
    return item.image.url if item.respond_to?(:image) && item.image.present?
    return item.image_asset if item.respond_to?(:image_asset) && item.image_asset.present?
    return item.hero_asset if item.respond_to?(:hero_asset) && item.hero_asset.present?

    content_card_image(item.place) if item.respond_to?(:place) && item.place
  end

  def content_card_description(item)
    truncate(strip_tags(item.description.to_s), length: 180)
  end
end
