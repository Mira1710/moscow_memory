class StoriesController < ApplicationController
  layout "design"

  def material
    catalogue = JSON.parse(File.read(Rails.root.join("config/design_cards.json")))
    @material = catalogue.values.flatten.find { |card| card["slug"] == params[:id] }
    raise ActiveRecord::RecordNotFound unless @material
    @page_title = "Статьи"
    @page_subtitle = @material["title"]
  end

  def show
    @story = helpers.design_stories.find { |story| story["slug"] == params[:id] }
    raise ActiveRecord::RecordNotFound unless @story
    @page_title = "Статьи"
    @page_subtitle = @story["screen"].delete_prefix("статья: ")
    @related_places = Place.order(:name).limit(4)
    @arbat = JSON.parse(File.read(Rails.root.join("config/design_arbat.json"))) if @story["slug"] == "arbat"
  end
end
