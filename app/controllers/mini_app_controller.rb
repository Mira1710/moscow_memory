class MiniAppController < ApplicationController
  layout "mini_app"
  before_action :load_journal
  after_action :prevent_caching

  def show
    @section = %w[walks petitions observations].include?(params[:section]) ? params[:section] : "walks"
    @petition = MiniAppPetition.new
    @stops = MiniAppRoute.stops
    @observation = @journal.observations.new
    @observations = @journal.observations.order(created_at: :desc)
  end

  def mode
    if @journal.update(mode: params[:mode])
      redirect_to mini_app_path, notice: "Режим прогулки изменён.", status: :see_other
    else
      redirect_to mini_app_path, alert: "Выберите режим Онлайн или В городе.", status: :see_other
    end
  end

  def complete
    key = params[:stop_key]
    if MiniAppRoute.stops.any? { |stop| stop[:key] == key }
      @journal.with_lock do
        @journal.update!(completed_stops: (@journal.completed_stops + [ key ]).uniq)
      end
    end
    redirect_to mini_app_path(anchor: key), status: :see_other
  end

  def sign
    petition = MiniAppPetition.find(params[:petition_id])
    petition.signatures.find_or_create_by!(mini_app_journal: @journal)

    redirect_to mini_app_path(section: "petitions", anchor: "petition-#{petition.id}"),
      notice: "Ваша поддержка сохранена.", status: :see_other
  end

  def create_petition
    fields = params.require(:petition).permit(:title, :place_name, :address, :description, :petition_url)
    @petition = MiniAppPetition.new(fields)
    @petition.mini_app_journal = @journal

    if @petition.save
      redirect_to mini_app_path(section: "petitions", anchor: "petition-#{@petition.id}"),
        notice: "Место добавлено. Теперь можно поделиться инициативой.", status: :see_other
    else
      @section = "petitions"
      @stops = MiniAppRoute.stops
      render :show, status: :unprocessable_entity
    end
  end

  def observe
    @observation = @journal.observations.new(params.require(:observation).permit(:stop_key, :body, :photo))
    if @observation.save
      redirect_to mini_app_path(section: "observations"), notice: "Наблюдение сохранено в личном дневнике.", status: :see_other
    else
      @section = "observations"
      @stops = MiniAppRoute.stops
      @observations = @journal.observations.where.not(id: nil).order(created_at: :desc)
      render :show, status: :unprocessable_entity
    end
  end

  def photo
    observation = @journal.observations.find(params[:id])
    raise ActiveRecord::RecordNotFound unless observation.photo.present?
    send_file observation.photo.path, type: observation.photo.content_type, disposition: "inline"
  end

  def api
    @stops = MiniAppRoute.stops
    @observations = @journal.observations.order(created_at: :desc)
    @petitions = MiniAppPetition.includes(:place)
      .left_joins(:signatures)
      .select("mini_app_petitions.*, COUNT(mini_app_signatures.id) AS supporters_count")
      .group("mini_app_petitions.id")
      .order(created_at: :desc)
    @signed_petition_ids = MiniAppSignature.where(mini_app_journal: @journal).pluck(:mini_app_petition_id)
  end

  private

  def prevent_caching
    response.headers["Cache-Control"] = "no-store"
  end

  def load_journal
    session[:mini_app_token] ||= SecureRandom.hex(32)
    @journal = MiniAppJournal.find_or_create_by!(visitor_token: session[:mini_app_token])
  end
end
