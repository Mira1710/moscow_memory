json.route do
  json.title MiniAppRoute::TITLE
  json.stops @stops do |stop|
    place = stop[:place]
    archive = place.historical_states.sort_by { |state| [state.year_from || 0, state.id] }
      .flat_map(&:images)
      .find(&:present?)

    json.key stop[:key]
    json.name place.name
    json.address place.address
    json.history place.description
    json.task stop[:task]
    json.image_url place.image.present? ? place.image.url : nil
    json.archive_url archive&.url
    json.sources place.sources
    json.observation_url mini_app_path(section: "observations", stop_key: stop[:key], anchor: "new-observation")

    if place.latitude && place.longitude
      json.map_url "https://yandex.ru/maps/?pt=#{place.longitude},#{place.latitude}&z=16&l=map"
    else
      json.map_url nil
    end
  end
end

json.modes %w[online city]
json.mode @journal.mode
json.completed_stops @journal.completed_stops
json.completed @stops.any? && @stops.all? { |stop| @journal.completed_stops.include?(stop[:key]) }

json.petitions @petitions do |petition|
  json.id petition.id
  json.title petition.title
  json.place_name petition.place_name
  json.address petition.address
  json.description petition.description
  json.petition_url petition.petition_url.presence
  json.supporters_count petition.supporters_count.to_i
  json.demo_supporters_count petition.demo_supporters_count
  json.signed @signed_petition_ids.include?(petition.id)
  json.share_url mini_app_url(section: "petitions", anchor: "petition-#{petition.id}")
  json.image_url petition.place&.image&.present? ? petition.place.image.url : nil
end

json.observations @observations do |observation|
  stop = @stops.find { |item| item[:key] == observation.stop_key }

  json.id observation.id
  json.stop_key observation.stop_key
  json.place_name stop ? stop[:name] : "Место не найдено"
  json.body observation.body
  json.created_at observation.created_at.iso8601
  json.photo_url observation.photo.present? ? mini_app_photo_path(observation) : nil
end
