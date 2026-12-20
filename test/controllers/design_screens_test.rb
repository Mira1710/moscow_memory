require "test_helper"

class DesignScreensTest < ActionDispatch::IntegrationTest
  def register
    post user_registration_path, params: { user: { name: "Исследователь", username: "design_reader", email: "design@example.test", password: "LongPassword123!", password_confirmation: "LongPassword123!" } }
  end

  test "article sections and filled stories render shared components" do
    %w[districts vanished archive].each do |section|
      get articles_path(section: section)
      assert_response :success
      assert_select ".O_HeaderPage", 1
      assert_select ".O_Footer", 1
    end
    %w[arbat zaryadye tram].each do |slug|
      get story_path(slug)
      assert_response :success
      assert_select ".O_ArticleHeader h1", 1
      assert_select ".M_Photo img", minimum: 1
    end
    get story_path("unknown")
    assert_response :not_found
    assert_select ".design-error-page", 1
  end

  test "map modes and expanded states use the matching cards" do
    petition = MiniAppPetition.create!(title: "Инициатива", place_name: "Дом", address: "Москва", description: "Сохранение дома")
    get memory_map_path(mode: "threatened", view: "full", item: "petition-#{petition.id}")
    assert_response :success
    assert_select ".atlas-workspace.list-expanded", 1
    assert_select 'template[data-place-id=?]', "petition-#{petition.id}"
    assert_select ".atlas-card[data-place-id=?]", "petition-#{petition.id}"
    get memory_map_path(mode: "routes", item: "route-city-layers")
    assert_response :success
    assert_select 'template[data-place-id=route-city-layers] .M_WalkArticle', 1
    assert_select 'template[data-place-id=route-zamoskvorechye] .source-route-stop', 5
    assert_select 'body[data-initial-item="route-city-layers"]', 1
    get memory_map_path(lost: "1")
    assert_select '.A_Switch[checked]', 1
  end

  test "profile tabs use real user collections" do
    register
    %w[overview favorites petitions routes settings].each do |tab|
      get profile_path(tab: tab)
      assert_response :success
      assert_select ".M_MenuProfile", 1
      assert_select ".design-profile-name h1", "Исследователь"
    end
  end

  test "petition draft validates every step and submits only once" do
    get new_petition_draft_path
    assert_redirected_to user_login_path
    register
    post petition_drafts_path, params: { step: 1, intent: "next", petition_draft: { address: "" } }
    assert_response :unprocessable_content
    assert_no_difference("PetitionDraft.count") { get new_petition_draft_path }
    post petition_drafts_path, params: { step: 1, intent: "next", petition_draft: { address: "Москва, улица Тестовая, 1", threat: "Снос или перестройка" } }
    draft = User.find_by!(username: "design_reader").petition_drafts.last
    assert_equal 2, draft.step
    patch petition_draft_path(draft), params: { step: 4, intent: "submit", petition_draft: { consent: "1", author_email: "design@example.test", author_name: "Автор" } }
    assert_response :unprocessable_content
    assert_nil draft.reload.submitted_at
    patch petition_draft_path(draft), params: { step: 2, intent: "next", petition_draft: { title: "Сохранить дом", summary: "Дом под угрозой", description: "Подробное описание", requirements: "Провести экспертизу" } }
    assert_equal 3, draft.reload.step
    patch petition_draft_path(draft), params: { step: 3, intent: "upload", petition_draft: { new_files: [fixture_file_upload("editor.png", "image/png")] } }
    assert_response :see_other
    assert_equal 1, draft.reload.files.size
    assert draft.files.first.path.start_with?(Rails.root.join("storage").to_s)
    get attachment_petition_draft_path(draft, index: 0)
    assert_response :success
    patch petition_draft_path(draft), params: { step: 3, intent: "next", petition_draft: { links: "https://example.test/source" } }
    assert_equal 4, draft.reload.step
    patch petition_draft_path(draft), params: { step: 4, intent: "submit", petition_draft: { author_name: "Автор", author_email: "author@example.test", consent: "0" } }
    assert_response :unprocessable_content
    assert_difference("ProfileSubmission.count", 1) do
      patch petition_draft_path(draft), params: { step: 4, intent: "submit", petition_draft: { author_name: "Автор", author_email: "author@example.test", consent: "1" } }
    end
    assert draft.reload.submitted_at
    assert_no_difference("ProfileSubmission.count") do
      patch petition_draft_path(draft), params: { step: 4, intent: "submit", petition_draft: { title: "Повторно" } }
    end
    delete user_logout_path
    post user_registration_path, params: { user: { name: "Другой", username: "other_reader", email: "other-design@example.test", password: "LongPassword123!", password_confirmation: "LongPassword123!" } }
    get edit_petition_draft_path(draft)
    assert_response :not_found
  end

  test "support is idempotent and does not change imported counts" do
    petition = MiniAppPetition.create!(title: "Инициатива", place_name: "Дом", address: "Москва", description: "Сохранение дома", demo_supporters_count: 1258)
    register
    assert_difference("MiniAppSignature.count", 1) { post support_petition_path(petition) }
    assert_no_difference("MiniAppSignature.count") { post support_petition_path(petition) }
    assert_equal 1258, petition.reload.demo_supporters_count
    get profile_path(tab: "petitions")
    assert_select ".design-card-title", text: "Инициатива"
  end
end

class DesignInteractionsTest < ActionDispatch::IntegrationTest
  def register
    post user_registration_path, params: { user: { name: "Автор", username: "interaction_reader", email: "interaction@example.test", password: "LongPassword123!", password_confirmation: "LongPassword123!" } }
  end

  test "comments require login and remain escaped" do
    assert_no_difference("ArticleComment.count") do
      post article_comments_path, params: { subject: "route-zamoskvorechye", body: "Комментарий" }
    end
    assert_redirected_to user_login_path
    register
    assert_difference("ArticleComment.count", 1) do
      post article_comments_path, params: { subject: "route-zamoskvorechye", body: "<script>alert(1)</script>" }
    end
    get memory_map_path(mode: "routes", item: "route-zamoskvorechye", view: "full")
    assert_response :success
    assert_select ".source-comment script", 0
    assert_includes response.body, "&lt;script&gt;"
    assert_no_difference("ArticleComment.count") do
      post article_comments_path, params: { subject: "invalid", body: "Комментарий" }
    end
    assert_response :not_found
  end

  test "source petition creates one signature for the current user" do
    register
    assert_difference("MiniAppSignature.count", 1) { post support_volkhonka_path }
    assert_no_difference("MiniAppSignature.count") { post support_volkhonka_path }
    assert_equal 8242, MiniAppPetition.find_by!(title: "Сохранить исторические дома на Волхонке").demo_supporters_count
  end

  test "filled material cards have destinations and local pictures" do
    get material_path("dom-narkomfina")
    assert_response :success
    assert_select ".source-material h1", "Дом Наркомфина"
    assert_select ".source-material img", 1
    get material_path("missing")
    assert_response :not_found
  end
end
