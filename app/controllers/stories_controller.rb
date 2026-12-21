class StoriesController < ApplicationController
  layout "design"

  def material
    @material = Article.find_by!(slug: params[:id])
    @page_title = "Статьи"
    @page_subtitle = @material.title
  end

  def show
    @story = Article.where(kind: %w[district vanished archive]).find_by!(slug: params[:id])
    @page_title = "Статьи"
    @page_subtitle = @story.header_label
    @related_places = Place.order(:name).limit(4)
    @arbat = @story if @story.slug == "arbat"
  end
end
