require "test_helper"

class PetitionsControllerTest < ActionDispatch::IntegrationTest
  def register
    post user_registration_path, params: {
      user: { name: "Читатель", username: "petition_reader", email: "petition-reader@example.test",
              password: "LongPassword123!", password_confirmation: "LongPassword123!" }
    }
  end

  test "JSON support returns the updated total without redirect and cannot sign twice" do
    petition = MiniAppPetition.create!(title: "Сохранить дом", place_name: "Дом", address: "Москва", description: "Инициатива", demo_supporters_count: 1258)
    register
    assert_difference("MiniAppSignature.count", 1) do
      post support_petition_path(petition), as: :json
    end
    assert_response :success
    assert_equal 1259, response.parsed_body["count"]
    assert_equal "1 259", response.parsed_body["formatted_count"]
    assert_no_difference("MiniAppSignature.count") do
      post support_petition_path(petition), as: :json
    end
    assert_equal 1259, response.parsed_body["count"]
    assert_equal 1258, petition.reload.demo_supporters_count
  end

  test "JSON support requires a signed in user" do
    petition = MiniAppPetition.create!(title: "Сохранить дом", place_name: "Дом", address: "Москва", description: "Инициатива")
    assert_no_difference("MiniAppSignature.count") do
      post support_petition_path(petition), as: :json
    end
    assert_response :unauthorized
    assert response.parsed_body["error"].present?
  end

  test "source petition supports JSON and keeps the initial counter" do
    register
    assert_difference("MiniAppSignature.count", 1) do
      post support_volkhonka_path, as: :json
    end
    assert_response :success
    assert_equal 8243, response.parsed_body["count"]
    assert_no_difference("MiniAppSignature.count") do
      post support_volkhonka_path, as: :json
    end
    assert_equal 8243, response.parsed_body["count"]
  end
end
