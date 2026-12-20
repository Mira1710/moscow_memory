module DesignHelper
  def design_detail(key)
    @design_details ||= JSON.parse(File.read(Rails.root.join("config/design_details.json")))
    @design_details.fetch(key)
  end

  def design_cards(screen)
    @design_cards ||= JSON.parse(File.read(Rails.root.join("config/design_cards.json")))
    @design_cards.fetch(screen, [])
  end

  def design_card_destination(card)
    title = card["title"].to_s.downcase
    return story_path("arbat") if title == "арбат"
    return story_path("zaryadye") if title.include?("зарядье")
    return story_path("tram") if title.include?("трамвай")
    material_path(card.fetch("slug"))
  end

  def design_stories
    @design_stories ||= JSON.parse(File.read(Rails.root.join("config/design_stories.json")))
  end

  def design_card_image(item)
    return item.image.url if item.respond_to?(:image) && item.image.present?
    item.place.image.url if item.respond_to?(:place) && item.place&.image.present?
  end

  def design_card_description(item)
    truncate(strip_tags(item.description.to_s), length: 180)
  end
end
