class PetitionDraftsController < ApplicationController
  layout "design"
  before_action :require_user
  before_action :set_draft, only: [:edit, :update, :show, :attachment]
  before_action :set_heading

  def new
    @draft = current_user.petition_drafts.new
    @step = 1
    render :edit
  end

  def create
    @draft = current_user.petition_drafts.new
    save_draft
  end

  def edit
    @step = params[:step].to_i.clamp(1, @draft.step)
    redirect_to petition_draft_path(@draft) if @draft.submitted_at
  end

  def update
    return redirect_to petition_draft_path(@draft) if @draft.submitted_at
    save_draft
  end

  def show
  end

  def attachment
    file = @draft.files[params[:index].to_i]
    raise ActiveRecord::RecordNotFound unless file&.file
    send_file file.path, disposition: "attachment", filename: File.basename(file.path)
  end

  private

  def set_draft
    @draft = current_user.petition_drafts.find(params[:id])
  end

  def set_heading
    @page_title = "Профиль"
    @page_subtitle = "Создать петицию"
  end

  def save_draft
    @step = params[:step].to_i.clamp(1, @draft.step)
    @draft.data = @draft.data.merge(draft_fields)
    uploads = Array(params.dig(:petition_draft, :new_files)).reject(&:blank?)
    @draft.files += uploads if uploads.any?
    @messages = validation_messages
    return render :edit, status: :unprocessable_content if @messages.any?

    next_step = [@step + 1, 4].min
    @draft.step = [@draft.step, next_step].max unless saving_without_validation?
    if @draft.save
      if params[:intent] == "submit"
        submit_draft
        redirect_to petition_draft_path(@draft), status: :see_other
      elsif params[:intent] == "draft"
        redirect_to profile_path(tab: "petitions"), notice: "Черновик сохранён.", status: :see_other
      else
        redirect_to edit_petition_draft_path(@draft, step: params[:intent] == "upload" ? @step : next_step), status: :see_other
      end
    else
      @messages = @draft.errors.full_messages
      render :edit, status: :unprocessable_content
    end
  end

  def draft_fields
    fields = params.require(:petition_draft).permit(
      :address, :place_id, :threat, :problem, :title, :summary,
      :description, :requirements, :links, :material_description,
      :material_source, :author_type, :author_name, :author_email, :consent
    )
    fields.to_h.transform_values { |value| value.to_s.first(5000) }
  end

  def saving_without_validation?
    %w[draft upload].include?(params[:intent])
  end

  def validation_messages
    return [] if saving_without_validation?
    return @draft.step_errors(@step) unless params[:intent] == "submit"

    [1, 2, 4].flat_map { |step| @draft.step_errors(step) }
  end

  def submit_draft
    @draft.with_lock do
      return if @draft.submitted_at

      current_user.profile_submissions.create!(
        kind: "petition",
        title: @draft.data["title"].first(150),
        description: @draft.data["summary"]
      )
      @draft.update!(submitted_at: Time.current)
    end
  end
end
