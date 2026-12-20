class PetitionDraft < ApplicationRecord
  belongs_to :user
  mount_uploaders :files, PetitionMaterialUploader
  before_save { self[:files] ||= [] }
  validates :step, inclusion: { in: 1..4 }
  validate :material_limits

  def step_errors(number)
    required = case number
    when 1 then { "address" => "Укажите адрес места", "threat" => "Выберите характер угрозы" }
    when 2 then { "title" => "Укажите название", "summary" => "Кратко опишите проблему", "description" => "Опишите ситуацию", "requirements" => "Укажите требования" }
    when 4 then { "author_name" => "Укажите инициатора", "author_email" => "Укажите контактную почту", "consent" => "Подтвердите согласие на обработку контактных данных" }
    else {}
    end
    messages = required.filter_map { |key, message| message if data[key].blank? }
    messages << "Подтвердите согласие на обработку контактных данных" if number == 4 && data["consent"] != "1"
    if number == 4 && data["author_email"].present? && !URI::MailTo::EMAIL_REGEXP.match?(data["author_email"])
      messages << "Проверьте контактную почту"
    end
    messages
  end

  private

  def material_limits
    errors.add(:files, "не больше 12 файлов") if files.size > 12
    files.each { |file| errors.add(:files, "каждый файл должен быть не больше 10 МБ") if file.size > 10.megabytes }
  end
end
