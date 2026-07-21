class PublicationsController < ApplicationController
  POLICY_CLASSES = {
    "Article" => ArticlePolicy
  }.freeze

  before_action :set_recording
  before_action :authorize_publication

  # POST /recordings/:recording_id/publication
  def create
    @recording.publish!

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @recording }
    end
  end

  # DELETE /recordings/:recording_id/publication
  def destroy
    @recording.unpublish!

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to @recording }
    end
  end

  private

  def set_recording
    @recording = recordings.find(params[:recording_id])
  end

  def authorize_publication
    head :forbidden unless publication_policy&.can_publish?(@recording)
  end

  def publication_policy
    policy_class = POLICY_CLASSES[@recording.recordable_type]
    policy_class&.new(person: Current.person, bucket: Current.bucket)
  end
end
