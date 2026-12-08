require "test_helper"

class MiniAppControllerTest < ActionDispatch::IntegrationTest
  setup do
    MiniAppRoute::STOPS.each do |stop|
      Place.create!(
        seed_key: stop[:seed_key],
        name: "Место #{stop[:key]}",
        address: "Адрес #{stop[:key]}",
        description: "История из базы #{stop[:key]}"
      )
    end
    @petition = MiniAppPetition.create!(
      title: "Сохраним башню",
      place_name: "Шуховская башня",
      address: "Шаболовка",
      description: "Инициатива по сохранению наследия",
      demo_supporters_count: 128
    )

  end

  test "page loads a JavaScript client instead of rendering stops into HTML" do
    get mini_app_path

    assert_response :success
    assert_select "body[data-mini-app-api='/api/v1/mini-app']"
    assert_select "script[type=module]", text: /import "mini_app"/
    assert_select "[data-stops]"
    assert_select "[data-stops] article.stop", count: 0
    assert_select "form[data-remote]", count: 0
  end

  test "API reads current records from the database in route order" do
    place = Place.find_by!(seed_key: "demo-zaryadye")
    place.update!(name: "Новое название", description: "Изменённая история")

    get "/api/v1/mini-app"

    assert_response :success
    assert_equal "application/json", response.media_type
    assert_equal "no-store", response.headers["Cache-Control"]
    stops = response.parsed_body.dig("route", "stops")
    assert_equal %w[zaryadye melnikov garage tower], stops.pluck("key")
    assert_equal "Новое название", stops.first["name"]
    assert_equal "Изменённая история", stops.first["history"]
    assert_nil stops.first["image_url"]
    assert_nil stops.first["archive_url"]
  end

  test "complete a walk, sign a trial petition and keep a private illustrated diary" do
    get mini_app_path
    post mini_app_mode_path, params: { mode: "city" }
    assert_response :see_other

    MiniAppRoute::STOPS.each do |stop|
      post mini_app_complete_path, params: { stop_key: stop[:key] }
      assert_response :see_other
    end

    post mini_app_complete_path, params: { stop_key: "tower" }
    get "/api/v1/mini-app"
    assert_equal false, response.parsed_body["petitions"].first["signed"]

    post mini_app_sign_path, params: { petition_id: @petition.id }
    assert_response :see_other

    photo = fixture_file_upload("editor.png", "image/png")
    post mini_app_observations_path, params: {
      observation: { stop_key: "tower", body: "Увидела сетчатый силуэт", photo: photo }
    }
    assert_response :see_other

    get "/api/v1/mini-app"
    data = response.parsed_body
    assert_equal "city", data["mode"]
    assert_equal 4, data["completed_stops"].size
    assert_equal true, data["completed"]
    assert_equal true, data["petitions"].first["signed"]
    assert_equal 128, data["petitions"].first["demo_supporters_count"]
    assert_equal 1, data["petitions"].first["supporters_count"]
    assert_equal "Увидела сетчатый силуэт", data["observations"].first["body"]

    photo_url = data["observations"].first["photo_url"]
    get photo_url
    assert_response :success
    assert_equal "image/png", response.media_type

    stranger = open_session
    stranger.get photo_url
    assert_equal 404, stranger.response.status
    stranger.get "/api/v1/mini-app"
    assert_empty stranger.response.parsed_body["observations"]
  end

  test "invalid inputs do not change progress or create observations" do
    get mini_app_path
    post mini_app_mode_path, params: { mode: "bad" }
    post mini_app_complete_path, params: { stop_key: "bad" }

    assert_no_difference "MiniAppObservation.count" do
      post mini_app_observations_path, params: { observation: { stop_key: "bad", body: "" } }
      assert_response :unprocessable_entity
      assert_select "div[role=alert]"

      post mini_app_observations_path, params: {
        observation: { stop_key: "tower", body: "Text", photo: fixture_file_upload("not-an-image.txt", "text/plain") }
      }
      assert_response :unprocessable_entity
    end

    get "/api/v1/mini-app"
    assert_empty response.parsed_body["completed_stops"]
    assert_equal "online", response.parsed_body["mode"]
  end

  test "API returns an empty route when database places are unavailable" do
    Place.where(seed_key: MiniAppRoute::STOPS.pluck(:seed_key)).destroy_all

    get "/api/v1/mini-app"

    assert_response :success
    assert_empty response.parsed_body.dig("route", "stops")
    assert_equal false, response.parsed_body["completed"]
    assert_equal 1, response.parsed_body["petitions"].size
  end
  test "support is counted once per journal and shared across visitors" do
    get mini_app_path
    2.times do
      post mini_app_sign_path, params: { petition_id: @petition.id }
      assert_response :see_other
    end
    assert_equal 1, @petition.signatures.count

    stranger = open_session
    stranger.post mini_app_sign_path, params: { petition_id: @petition.id }
    assert_equal 303, stranger.response.status

    get "/api/v1/mini-app"
    petition = response.parsed_body["petitions"].first
    assert_equal 2, petition["supporters_count"]
    assert_equal 128, petition["demo_supporters_count"]
    assert_equal true, petition["signed"]
  end

  test "visitor can publish a place with a share link" do
    get mini_app_path(section: "petitions")
    assert_select "summary", text: "Добавить место"

    assert_difference "MiniAppPetition.count", 1 do
      post mini_app_petitions_path, params: {
        petition: {
          title: "Сохраним двор",
          place_name: "Старый двор",
          address: "Москва, тестовый адрес",
          description: "Важно сохранить исторические детали",
          petition_url: "https://example.com/petition",
          demo_supporters_count: 9999
        }
      }
      assert_response :see_other
    end

    created = MiniAppPetition.order(:id).last
    assert_equal 0, created.demo_supporters_count
    assert created.mini_app_journal_id.present?

    stranger = open_session
    stranger.get "/api/v1/mini-app"
    petition = stranger.response.parsed_body["petitions"].find { |item| item["id"] == created.id }
    assert_equal "Сохраним двор", petition["title"]
    assert_equal 0, petition["supporters_count"]
    assert_equal false, petition["signed"]
    assert_includes petition["share_url"], "#petition-#{created.id}"
  end

  test "invalid petition data and unsafe external links are rejected" do
    get mini_app_path
    assert_no_difference "MiniAppPetition.count" do
      post mini_app_petitions_path, params: { petition: { title: "" } }
      assert_response :unprocessable_entity
      assert_select "div[role=alert]"

      post mini_app_petitions_path, params: {
        petition: {
          title: "Место", place_name: "Дом", address: "Москва",
          description: "Описание", petition_url: "javascript:alert(1)"
        }
      }
      assert_response :unprocessable_entity
    end
  end

end
