class PagesController < ApplicationController
  layout "design"

  def routes
    @page_title = "Маршруты"
    @route_sections = YAML.safe_load_file(Rails.root.join("config/walking_routes.yml")).fetch("sections")
  end

  def articles
    @page_title = "Статьи"
    @article_sections = YAML.safe_load_file(Rails.root.join("config/article_catalogue.yml")).fetch("sections")
    @article_section = @article_sections.find { |section| section["id"] == params[:section] }
    @page_subtitle = @article_section&.fetch("title")
    @catalogue_sections = []
    if @article_section
      cards = helpers.design_cards("статьи: #{@article_section.fetch('title').downcase}")
      introductions = cards.select { |card| card["x"] == 0 }
      introductions.each_with_index do |intro, index|
        next_intro = introductions[index + 1]
        members = cards.select do |card|
          card["x"] > 0 && card["y"] >= intro["y"] && (!next_intro || card["y"] < next_intro["y"])
        end
        @catalogue_sections << { intro: intro, cards: members }
      end
      @article_group = @catalogue_sections.find { |section| section[:intro]["slug"] == params[:group] }
    end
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
