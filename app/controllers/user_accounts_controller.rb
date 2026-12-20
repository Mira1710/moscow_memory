class UserAccountsController < ApplicationController
  layout "design"
  before_action :set_page_heading
  before_action :require_user, only: [ :show, :update ]
  rate_limit to: 10, within: 3.minutes, only: [ :create, :login ], with: -> { redirect_to user_login_path, alert: "Слишком много попыток. Попробуйте позже." }

  def new
    return redirect_to profile_path if current_user
    @user = User.new(name: params[:name].to_s.first(80), email: params[:email].to_s.first(254))
  end

  def create
    @user = User.new(params.require(:user).permit(:name, :username, :email, :password, :password_confirmation))
    if @user.save
      sign_in(@user)
      redirect_to profile_path, status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    @user.errors.add(:base, "Почта или ник уже заняты.")
    render :new, status: :unprocessable_content
  end

  def login_form
    redirect_to profile_path if current_user
  end

  def login
    user = User.authenticate_by(email: params[:email].to_s.strip.downcase, password: params[:password].to_s)
    if user
      sign_in(user)
      redirect_to profile_path, status: :see_other
    else
      flash.now[:alert] = "Неверная почта или пароль."
      render :login_form, status: :unprocessable_content
    end
  end

  def logout
    session.delete(:user_id)
    session.delete(:user_session_version)
    redirect_to user_login_path, status: :see_other
  end

  def show
    load_profile
  end

  def update
    @user = current_user
    unless @user.authenticate(params[:current_password].to_s)
      redirect_to profile_path(tab: "settings", anchor: "profile-settings"), alert: "Для сохранения введите текущий пароль.", status: :see_other
      return
    end
    attributes = params.require(:user).permit(:name, :username, :email, :password, :password_confirmation, notification_preferences: [ :forum, :moderation, :articles, :routes, :markers ])
    attributes = attributes.except(:password, :password_confirmation) if attributes[:password].blank?
    if @user.update(attributes)
      @user.increment!(:session_version)
      session[:user_session_version] = @user.session_version
      redirect_to profile_path(tab: "settings", anchor: "profile-settings"), notice: "Настройки сохранены.", status: :see_other
    else
      load_profile
      @profile_tab = "settings"
      render :show, status: :unprocessable_content
    end
  end

  private

  def set_page_heading
    @page_title = "Профиль"
  end

  def load_profile
    @profile_tab = %w[overview favorites petitions routes archive points settings].include?(params[:tab]) ? params[:tab] : "overview"
    @submissions = current_user.profile_submissions.order(created_at: :desc).to_a
    @favorites = current_user.favorite_places.order(:name).to_a
    @journal = current_user.mini_app_journal
    @journal ||= MiniAppJournal.find_by(visitor_token: session[:mini_app_token]) if session[:mini_app_token]
    @signed_petitions = @journal ? MiniAppPetition.joins(:signatures).where(mini_app_signatures: { mini_app_journal_id: @journal.id }).distinct.to_a : []
    @completed_routes = 0
    stops = MiniAppRoute.stops
    if @journal && stops.any?
      completed = stops.all? { |stop| @journal.completed_stops.include?(stop[:key]) }
      @completed_routes = 1 if completed
    end
  end

  def sign_in(user)
    admin_session = session.to_hash.slice("admin_user_id", "admin_authenticated_at")
    reset_session
    session.update(admin_session)
    session[:tab_login_role] = "user"
    session[:user_id] = user.id
    session[:user_session_version] = user.session_version
  end
end
