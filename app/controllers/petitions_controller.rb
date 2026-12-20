class PetitionsController < ApplicationController
  before_action :require_signer

  def volkhonka
    petition = MiniAppPetition.find_or_create_by!(title: "Сохранить исторические дома на Волхонке") do |item|
      item.place_name = "Дома на Волхонке"
      item.address = "Москва, улица Волхонка, 5/6, строения 4 и 9"
      item.description = "Сохранение исторических домов на Волхонке. Приостановить подготовку к сносу до проведения независимой технической экспертизы."
      item.demo_supporters_count = 8242
    end
    sign_petition(petition)
    support_response(petition, memory_map_path(mode: "threatened", item: "petition-volkhonka", view: "full"))
  end

  def support
    petition = MiniAppPetition.find(params[:id])
    journal = sign_petition(petition)
    session[:mini_app_token] = journal.visitor_token
    support_response(petition, memory_map_path(mode: "threatened", item: "petition-#{petition.id}", view: params[:view]))
  end

  private

  def require_signer
    return if current_user
    if request.format.json?
      render json: { error: "Войдите в профиль, чтобы подписать петицию." }, status: :unauthorized
    else
      require_user
    end
  end

  def support_response(petition, destination)
    count = petition.demo_supporters_count + petition.signatures.count
    respond_to do |format|
      format.html { redirect_to destination, notice: "Ваша поддержка сохранена.", status: :see_other }
      format.json { render json: { count: count, formatted_count: helpers.number_with_delimiter(count, delimiter: " ") } }
    end
  end

  def sign_petition(petition)
    journal = nil
    current_user.with_lock do
      journal = current_user.mini_app_journal
      journal ||= current_user.create_mini_app_journal!(visitor_token: SecureRandom.hex(32))
    end
    petition.with_lock do
      petition.signatures.find_or_create_by!(mini_app_journal: journal)
    end
    journal
  end
end
