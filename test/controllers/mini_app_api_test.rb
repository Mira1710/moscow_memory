require "test_helper"

class MiniAppApiTest < ActionDispatch::IntegrationTest
  setup do
    MiniAppRoute::STOPS.each do |stop|
      Place.create!(seed_key: stop[:seed_key], name: "Место #{stop[:key]}", address: "Москва", description: "История из базы")
    end
    @petition = MiniAppPetition.create!(title: "Сохраним башню", place_name: "Шуховская башня", address: "Шаболовка", description: "Сохранение наследия", demo_supporters_count: 128)
    @api = "/api/v1/mini-app"
  end

  test "old page redirects to the separate frontend" do
    get mini_app_path(section: "petitions")
    assert_redirected_to "http://localhost:8080/?section=petitions"
  end

  test "API reads current database records in route order" do
    Place.find_by!(seed_key: "demo-zaryadye").update!(name: "Новое название", description: "Изменённая история")
    get @api
    assert_response :success
    assert_equal "application/json", response.media_type
    assert_equal "no-store", response.headers["Cache-Control"]
    data = response.parsed_body
    assert data["csrf_token"].present?
    stops = data.dig("route", "stops")
    assert_equal %w[zaryadye melnikov garage tower], stops.pluck("key")
    assert_equal "Новое название", stops.first["name"]
    assert_equal "Изменённая история", stops.first["history"]
    assert_nil stops.first["image_url"]
    assert_nil stops.first["archive_url"]
    assert_not stops.first.key?("observation_url")
    assert_not data["petitions"].first.key?("share_url")
  end

  test "API saves mode progress and support without redirects" do
    post "#{@api}/mode", params: { mode: "city" }, as: :json
    assert_response :success
    assert_equal "city", response.parsed_body["mode"]
    MiniAppRoute::STOPS.each do |stop|
      post "#{@api}/complete", params: { stop_key: stop[:key] }, as: :json
      assert_response :success
    end
    post "#{@api}/complete", params: { stop_key: "tower" }, as: :json
    assert_equal 4, response.parsed_body["completed_stops"].size
    assert_equal true, response.parsed_body["completed"]
    2.times do
      post "#{@api}/sign", params: { petition_id: @petition.id }, as: :json
      assert_response :success
    end
    assert_equal 1, @petition.signatures.count
    petition = response.parsed_body["petitions"].first
    assert_equal true, petition["signed"]
    assert_equal 1, petition["supporters_count"]
    assert_equal 128, petition["demo_supporters_count"]
    get @api
    assert_equal "city", response.parsed_body["mode"]
    assert_equal 4, response.parsed_body["completed_stops"].size
  end

  test "photo and diary are only accessible to their visitor" do
    assert_difference "MiniAppObservation.count", 1 do
      post "#{@api}/observations", params: {
        observation: { stop_key: "tower", body: "Увидела сетчатый силуэт", photo: fixture_file_upload("editor.png", "image/png") }
      }
      assert_response :created
    end
    observation = response.parsed_body["observations"].first
    assert_equal "Увидела сетчатый силуэт", observation["body"]
    assert_match %r{\A/api/v1/mini-app/observations/\d+/photo\z}, observation["photo_url"]
    get observation["photo_url"]
    assert_response :success
    assert_equal "image/png", response.media_type
    assert_equal "no-store", response.headers["Cache-Control"]
    stranger = open_session
    stranger.get observation["photo_url"]
    assert_equal 404, stranger.response.status
    assert_equal "application/json", stranger.response.media_type
    stranger.get @api
    assert_empty stranger.response.parsed_body["observations"]
  end

  test "invalid inputs return JSON errors without changing records" do
    post "#{@api}/mode", params: { mode: "bad" }, as: :json
    assert_response :unprocessable_entity
    assert response.parsed_body["errors"].any?
    post "#{@api}/complete", params: { stop_key: "bad" }, as: :json
    assert_response :unprocessable_entity
    assert_no_difference "MiniAppObservation.count" do
      post "#{@api}/observations", params: { observation: { stop_key: "bad", body: "" } }, as: :json
      assert_response :unprocessable_entity
      assert_equal "application/json", response.media_type
      post "#{@api}/observations", params: {
        observation: { stop_key: "tower", body: "Текст", photo: fixture_file_upload("not-an-image.txt", "text/plain") }
      }
      assert_response :unprocessable_entity
    end
    get @api
    assert_empty response.parsed_body["completed_stops"]
    assert_equal "online", response.parsed_body["mode"]
  end

  test "empty database yields an empty route" do
    Place.where(seed_key: MiniAppRoute::STOPS.pluck(:seed_key)).destroy_all
    get @api
    assert_response :success
    assert_empty response.parsed_body.dig("route", "stops")
    assert_equal false, response.parsed_body["completed"]
  end

  test "petition is public while support belongs to each diary" do
    fields = {
      title: "Сохраним двор", place_name: "Старый двор", address: "Москва", description: "Исторические детали",
      petition_url: "https://example.com/petition", demo_supporters_count: 9999
    }
    assert_difference "MiniAppPetition.count", 1 do
      post "#{@api}/petitions", params: { petition: fields }, as: :json
      assert_response :created
    end
    created = MiniAppPetition.find(response.parsed_body["created_id"])
    assert created.mini_app_journal_id.present?
    assert_equal 0, created.demo_supporters_count
    post "#{@api}/sign", params: { petition_id: created.id }, as: :json
    assert_response :success
    stranger = open_session
    stranger.get @api
    petition = stranger.response.parsed_body["petitions"].find { |item| item["id"] == created.id }
    assert_equal "Сохраним двор", petition["title"]
    assert_equal 1, petition["supporters_count"]
    assert_equal false, petition["signed"]
    stranger.post "#{@api}/sign", params: { petition_id: created.id }, as: :json
    assert_equal 200, stranger.response.status
    assert_equal 2, created.signatures.count
  end

  test "invalid links and missing records return JSON errors" do
    assert_no_difference "MiniAppPetition.count" do
      post "#{@api}/petitions", params: { petition: { title: "" } }, as: :json
      assert_response :unprocessable_entity
      post "#{@api}/petitions", params: {
        petition: { title: "Место", place_name: "Дом", address: "Москва", description: "Описание", petition_url: "javascript:alert(1)" }
      }, as: :json
      assert_response :unprocessable_entity
    end
    post "#{@api}/observations", params: {}, as: :json
    assert_response :bad_request
    post "#{@api}/sign", params: { petition_id: -1 }, as: :json
    assert_response :not_found
    assert_equal "application/json", response.media_type
  end

  test "writes require a CSRF token and reject a foreign origin" do
    controller = Api::V1::MiniAppController
    previous = controller.allow_forgery_protection
    controller.allow_forgery_protection = true
    begin
      get @api
      token = response.parsed_body["csrf_token"]
      post "#{@api}/mode", params: { mode: "city" }, as: :json
      assert_response :unprocessable_entity
      post "#{@api}/mode", params: { mode: "city" }, headers: { "X-CSRF-Token" => token }, as: :json
      assert_response :success
      assert_equal "city", response.parsed_body["mode"]
      post "#{@api}/mode", params: { mode: "online" }, headers: { "X-CSRF-Token" => token, "Origin" => "https://other.example" }, as: :json
      assert_response :unprocessable_entity
    ensure
      controller.allow_forgery_protection = previous
    end
  end
end
