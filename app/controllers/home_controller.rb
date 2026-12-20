class HomeController < ApplicationController
  def index
    @query = params[:q].to_s.strip.first(200)
    if @query.present?
      term = "%#{Place.sanitize_sql_like(@query)}%"
      @search_results = Place.where("name ILIKE :term OR address ILIKE :term OR description ILIKE :term", term: term).order(:name).limit(12)
    end
    render layout: "homepage"
  end

  def map
    @places = Place.includes(:historical_states).order(:name)
    @source_coordinates = JSON.parse(File.read(Rails.root.join("config/design_map_coordinates.json")))
    @query = params[:q].to_s.strip.first(200)
    @mode = %w[threatened routes].include?(params[:mode]) ? params[:mode] : "history"
    @expanded = params[:view] == "full"
    comparisons = JSON.parse(File.read(Rails.root.join("config/design_comparisons.json")))
    @lost = params[:lost] == "1"
    comparison_mode = @lost ? "lost" : "history"
    comparison_mode = "threatened" if @mode == "threatened"
    @source_comparison = comparisons[comparison_mode]
    @source_cards = helpers.design_cards(@lost ? "карта: история: исчезнувшее double" : "карта: история: сохранившееся double")
    @initial_item = params[:item].presence || params[:place_id].to_s
    @map_petitions = MiniAppPetition.includes(:place, :signatures).order(created_at: :desc)
    @route_stops = MiniAppRoute.stops
    @lost_story_place = Place.find_by(seed_key: "demo-zaryadye")
    @district_groups = JSON.parse(File.read(Rails.root.join("config/moscow_districts.json")))
    @areas = @district_groups.keys
    @districts = @district_groups.values.flat_map { |group| group.fetch("districts") }
    @district_areas = {}
    @district_groups.each do |area, group|
      group.fetch("districts").each { |district| @district_areas[district] = area }
    end
    @threatened_ids = MiniAppPetition.where.not(place_id: nil).pluck(:place_id)
    @map_categories = Place::CATEGORIES.except("lost")
    @map_categories.delete("metro") unless @places.any? { |place| place.category == "metro" }
    render layout: "map"
  end
end
