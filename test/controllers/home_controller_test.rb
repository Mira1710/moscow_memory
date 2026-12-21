require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "map renders database places and their history with escaped content" do
    place = places(:one)
    place.update!(name: "<script>alert(1)</script>")
    get memory_map_url
    assert_response :success
    assert_select '[data-controller="memory-map"]'
    assert_select 'template[data-place-id="' + place.id.to_s + '"]', 1
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
    assert_select "template script", 0
    assert_select ".historical-state", 2
    assert_select "#memory-article[hidden]", 1
    assert_select ".atlas-map-column .map", 1
    assert_select ".home-rail", 1
    assert_select "#home-navigation nav a", 4
    assert_select ".atlas-card", Place.map_entries.count
    assert_select ".atlas-search input[name=q]", 1
    assert_select "script", { text: /L.map/, count: 0 }
  end

  test "homepage uses new layout and local design assets" do
    get root_url
    assert_response :success
    assert_select "body.home-page"
    assert_select "h1", text: "Москведение: архив архитектурной истории Москвы"
    assert_select ".home-map-preview[href=?]", memory_map_path
    assert_select ".home-map-preview img", 2
    assert_select "a[href=?]", memory_map_path, text: /Исследовать историю/
    assert_select ".source-card", 19
    assert_select ".source-card .source-photo img", 19
    assert_select "#home-navigation nav a", 4
    assert_select "form.home-search[method=get]"
    assert_select "form[action=?] input[name=consent][type=checkbox]", launch_subscriptions_path
    assert_select ".home-page .moscow-memory", 0
  end

  test "homepage searches names and addresses and escapes output" do
    place = places(:one)
    place.update!(name: "Усадьба <script>alert(1)</script>", address: "Москва, Тестовый переулок")
    get root_url, params: { q: "Тестовый переулок" }
    assert_response :success
    assert_select "#search-results a[href=?]", place_path(place)
    assert_select "#search-results script", 0
    assert_includes response.body, "Усадьба &lt;script&gt;"
    get root_url, params: { q: "%" }
    assert_select "#search-results li", 0
  end

  test "registration receives name and email from the homepage" do
    get user_registration_url, params: { name: "Мира", email: "mira@example.test" }
    assert_response :success
    assert_select "input[name='user[name]'][value='Мира']"
    assert_select "input[name='user[email]'][value='mira@example.test']"
  end

  test "map exposes saved area and district filters" do
    places(:one).update!(administrative_area: "ЦАО", district: "Арбат")
    get memory_map_url, params: { q: "дом" }
    assert_response :success
    assert_select 'body[data-mode="history"]'
    assert_select '.atlas-filter[data-filter="area"] button[value="ЦАО"]'
    assert_select '.atlas-filter[data-filter="area"] button', 13
    assert_select '.atlas-filter[data-filter="district"] button[value="Арбат"][data-area="ЦАО"]'
    assert_select '.atlas-filter[data-filter="district"] button', 133
    assert_select ".atlas-tools select", 0
    assert_select 'template[data-area="ЦАО"][data-district="Арбат"]'
    assert_select '.atlas-search input[value="дом"]'
  end
end
