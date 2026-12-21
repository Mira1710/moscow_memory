require "test_helper"

class SeededContentTest < ActionDispatch::IntegrationTest
  test "seeds are repeatable and preserve edited content and signatures" do
    article = Article.find_by!(slug: "arbat")
    article.update!(title: "Отредактированный Арбат")
    card = ContentCard.find_by!(seed_key: "home-explore/0")
    card.update!(title: "Изменённая карточка")
    petition = MiniAppPetition.find_by!(seed_key: "site-doma-na-volkhonke")
    journal = MiniAppJournal.create!(visitor_token: SecureRandom.hex(32))
    signature = petition.signatures.create!(mini_app_journal: journal)
    models = [ Article, ContentSection, ContentCard, ContentBlock, ArticlePeriod, RouteStop,
              AdministrativeArea, District, MapComparison, Place, MiniAppPetition, MiniAppSignature ]
    counts = models.map(&:count)

    2.times { load Rails.root.join("db/seeds/content.rb") }

    assert_equal counts, models.map(&:count)
    assert_equal "Отредактированный Арбат", article.reload.title
    assert_equal "Изменённая карточка", card.reload.title
    assert petition.reload.signatures.exists?(signature.id)
    assert_equal "petition-volkhonka", petition.map_key
  end

  test "pages read edited database records and search seeded articles" do
    card = ContentCard.find_by!(seed_key: "home-explore/0")
    card.update!(title: "Карточка из базы")
    get root_path
    assert_response :success
    assert_select ".source-card-title", text: "Карточка из базы"

    article = Article.find_by!(slug: "arbat")
    article.update!(title: "Арбат из базы")
    get story_path("arbat")
    assert_select "h1", text: "Арбат из базы"

    get root_path(q: "Наркомфина")
    assert_select "#search-results a", text: /Наркомфина/
  end

  test "map includes both preservation states without duplicates" do
    get memory_map_path
    assert_response :success
    assert_select 'template[data-place-id="source-dom-narkomfina"][data-lost="false"]', 1
    assert_select 'template[data-place-id="source-sukhareva-bashnya"][data-lost="true"]', 1
    assert_select '.atlas-card[data-place-id="source-dom-narkomfina"] img', 1
    get memory_map_path(mode: "threatened")
    assert_select 'template[data-place-id="petition-volkhonka"]', 1
    assert_select '.atlas-card[data-place-id="petition-volkhonka"] img', 1
  end
end
