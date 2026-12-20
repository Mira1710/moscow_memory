class DesignErrorsController < ApplicationController
  layout "design"

  def show
    @page_title = "Москведение"
    @places = Place.order(:name).limit(2)
    render :show, status: :not_found
  end
end
