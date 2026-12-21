class PagesController < ApplicationController
  layout "design"

  def routes
    @page_title = "Маршруты"
    @route_sections = ContentSection.where(kind: "walking_routes").includes(content_cards: :article).order(:position)
  end

  def articles
    @page_title = "Статьи"
    @article_sections = ContentSection.where(kind: "catalogue").order(:position)
    @article_section = @article_sections.find { |section| section.key == "catalogue-#{params[:section]}" }
    @page_subtitle = @article_section&.title
    @catalogue_sections = @article_section ? @article_section.children.includes(content_cards: :article) : []
    @article_group = @catalogue_sections.find { |section| section.intro_card.slug == params[:group] }
    @selected_topic = params[:topic] if Place::ARTICLE_TOPICS.key?(params[:topic])
    @places = Place.order(:name)
    @places = @places.where(article_topic: @selected_topic) if @selected_topic
  end

  def forum
    @page_title = "Форум"
  end

  def about
    @page_title = "О нас"
  end

  def profile
  end
end
