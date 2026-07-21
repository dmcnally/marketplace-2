class Operations::Actions
  def initialize(view:, person:, bucket: nil)
    @view = view
    @person = person
    @bucket = bucket
  end

  def banner_exit_bucket_button
    return unless person.operator? && bucket.present?

    view.button_to "Exit Bucket",
                   view.bucket_switch_path(bucket),
                   method: :delete,
                   class: "operator-banner__link operator-banner__button",
                   form_class: "operator-banner__form"
  end

  private

  attr_reader :view, :person, :bucket
end
