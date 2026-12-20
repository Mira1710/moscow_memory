module Api
  module V1
    class MiniAppController < ActionController::Base
      protect_from_forgery with: :exception
      before_action :load_journal
      after_action :prevent_caching

      rescue_from ActiveRecord::RecordNotFound do
        render json: { errors: ["Запись не найдена."] }, status: :not_found
      end

      rescue_from ActionController::ParameterMissing do
        render json: { errors: ["Не переданы обязательные поля."] }, status: :bad_request
      end

      rescue_from ActionController::InvalidAuthenticityToken do
        render json: { errors: ["Сессия изменилась. Обновите страницу и повторите действие."] }, status: :unprocessable_entity
      end

      def show
        render_state
      end

      def mode
        if @journal.update(mode: params[:mode])
          render_state(message: "Режим прогулки изменён.")
        else
          render json: { errors: ["Выберите режим Онлайн или В городе."] }, status: :unprocessable_entity
        end
      end

      def complete
        key = params[:stop_key]
        unless MiniAppRoute.stops.any? { |stop| stop[:key] == key }
          render json: { errors: ["Остановка не найдена."] }, status: :unprocessable_entity
          return
        end

        @journal.with_lock do
          @journal.update!(completed_stops: (@journal.completed_stops + [key]).uniq)
        end
        render_state(message: "Остановка отмечена.")
      end

      def sign
        petition = MiniAppPetition.find(params[:petition_id])
        petition.with_lock do
          petition.signatures.find_or_create_by!(mini_app_journal: @journal)
        end
        render_state(message: "Ваша поддержка сохранена.")
      end

      def create_petition
        fields = params.require(:petition).permit(:title, :place_name, :address, :description, :petition_url)
        petition = @journal.petitions.new(fields)

        if petition.save
          render_state(status: :created, message: "Место добавлено. Теперь можно поделиться инициативой.", created_id: petition.id)
        else
          render json: { errors: petition.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def observe
        fields = params.require(:observation).permit(:stop_key, :body, :photo)
        observation = @journal.observations.new(fields)

        if observation.save
          render_state(status: :created, message: "Наблюдение сохранено в личном дневнике.")
        else
          render json: { errors: observation.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def photo
        observation = @journal.observations.find(params[:id])
        raise ActiveRecord::RecordNotFound unless observation.photo.present?

        send_file observation.photo.path, type: observation.photo.content_type, disposition: "inline"
      end

      private

      def render_state(status: :ok, message: nil, created_id: nil)
        @message = message
        @created_id = created_id
        @stops = MiniAppRoute.stops
        @observations = @journal.observations.order(created_at: :desc)
        @petitions = MiniAppPetition.includes(place: :historical_states)
          .left_joins(:signatures)
          .select("mini_app_petitions.*, COUNT(mini_app_signatures.id) AS supporters_count")
          .group("mini_app_petitions.id")
          .order(created_at: :desc)
        @signed_petition_ids = @journal.signatures.pluck(:mini_app_petition_id)
        render :show, formats: [:json], status: status
      end

      def prevent_caching
        response.headers["Cache-Control"] = "no-store"
      end

      def load_journal
        session[:mini_app_token] ||= SecureRandom.hex(32)
        @journal = MiniAppJournal.find_or_create_by!(visitor_token: session[:mini_app_token])
      end
    end
  end
end
