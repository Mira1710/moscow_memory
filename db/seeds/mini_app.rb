Place.find_or_create_by!(seed_key: "demo-garage") do |place|
  place.name = "Бахметьевский гараж"
  place.category = "industrial"
  place.address = "Москва, улица Образцова, 19А"
  place.latitude = 55.7903
  place.longitude = 37.6089
  place.year_from = 1926
  place.founded = "1926–1927 годы"
  place.architect = "Константин Мельников, Владимир Шухов"
  place.description = "Бахметьевский гараж — памятник московского авангарда. Бывший автобусный гараж используется как музейное пространство. Рассмотрите здание с улицы и сравните его с другими остановками маршрута."
end

MiniAppPetition.find_or_create_by!(seed_key: "shukhov") do |petition|
  petition.place = Place.find_by(seed_key: "demo-shukhov")
  petition.title = "Сохраним Шуховскую башню"
  petition.place_name = "Шуховская башня"
  petition.address = "Москва, улица Шаболовка"
  petition.description = "Поддержите бережное сохранение инженерного наследия и изучение истории башни. Здесь можно собрать инициативу и поделиться ею с другими."
  petition.demo_supporters_count = 1258
end
