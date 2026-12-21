class HomeController < ApplicationController
  def index
    @query = params[:q].to_s.strip.first(200)
    if @query.present?
      term = "%#{Place.sanitize_sql_like(@query)}%"
      @search_results = Place.where("name ILIKE :term OR address ILIKE :term OR description ILIKE :term", term: term).order(:name).limit(12)
      linked_articles = @search_results.filter_map(&:article_id)
      @article_search_results = Article.where("title ILIKE :term OR description ILIKE :term", term: term).where.not(id: linked_articles).order(:title).limit(12)
    end
    render layout: "homepage"
  end

  def map
    @places = Place.map_entries.includes(:historical_states, :article)
    @query = params[:q].to_s.strip.first(200)
    @mode = %w[threatened routes].include?(params[:mode]) ? params[:mode] : "history"
    @expanded = params[:view] == "full"
    @lost = params[:lost] == "1"
    comparison_mode = @lost ? "lost" : "history"
    comparison_mode = "threatened" if @mode == "threatened"
    @source_comparison = MapComparison.find_by!(key: comparison_mode)
    @initial_item = params[:item].presence || params[:place_id].to_s
    if params[:place_id].present?
      @initial_item = Place.find_by(id: params[:place_id])&.map_key || @initial_item
    end
    @map_petitions = MiniAppPetition.includes(:place, :signatures).order(created_at: :desc)
    @route_stops = MiniAppRoute.stops
    @source_route = Article.find_by!(detail_key: "route")
    @areas = AdministrativeArea.order(:position).pluck(:code)
    @districts = District.order(:position, :id).pluck(:name)
    @district_areas = District.joins(:administrative_area).pluck(:name, "administrative_areas.code").to_h
    @threatened_ids = @map_petitions.filter_map(&:place_id)
    @map_categories = Place::CATEGORIES.except("lost")
    @map_categories.delete("metro") unless @places.any? { |place| place.category == "metro" }
    render layout: "map"
  end
end
