class MiniAppRoute
  TITLE = "Четыре слоя Москвы".freeze

  STOPS = [
    {
      key: "zaryadye",
      seed_key: "demo-zaryadye",
      task: "Найдите соседство старого и нового. Как меняется масштаб города?"
    },
    {
      key: "melnikov",
      seed_key: "demo-melnikov",
      task: "Рассмотрите форму окон и представьте, как свет движется внутри дома."
    },
    {
      key: "garage",
      seed_key: "demo-garage",
      task: "Какие детали выдают первоначальное назначение здания?"
    },
    {
      key: "tower",
      seed_key: "demo-shukhov",
      task: "Рассмотрите силуэт башни с улицы. Что напоминает её конструкция?"
    }
  ].freeze

  def self.stops
    places = Place.where(seed_key: STOPS.pluck(:seed_key))
      .includes(:historical_states)
      .index_by(&:seed_key)

    STOPS.filter_map do |stop|
      place = places[stop[:seed_key]]
      next unless place

      {
        key: stop[:key],
        task: stop[:task],
        name: place.name,
        address: place.address,
        history: place.description,
        place: place
      }
    end
  end
end
