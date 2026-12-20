class ArticleCommentsController < ApplicationController
  before_action :require_user

  def create
    subject = params[:subject].to_s
    if subject.start_with?("place-")
      Place.find(subject.delete_prefix("place-"))
      destination = memory_map_path(place_id: subject.delete_prefix("place-"), view: "full")
    elsif subject.match?(/\Apetition-\d+\z/)
      MiniAppPetition.find(subject.delete_prefix("petition-"))
      destination = memory_map_path(mode: "threatened", item: subject, view: "full")
    elsif subject == "petition-volkhonka" || subject == "route-zamoskvorechye"
      mode = subject == "petition-volkhonka" ? "threatened" : "routes"
      destination = memory_map_path(mode: mode, item: subject, view: "full")
    else
      raise ActiveRecord::RecordNotFound
    end
    comment = ArticleComment.new(user: current_user, subject: subject, body: params[:body].to_s.strip)
    if comment.save
      redirect_to destination, notice: "Комментарий опубликован.", status: :see_other
    else
      redirect_to destination, alert: "Напишите комментарий длиной до 5000 символов.", status: :see_other
    end
  end
end
