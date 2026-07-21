require "test_helper"

class PublicationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @article = Article.new(title: "Test Article", body: "Test body")
    @recording = Current.bucket.recordings.create!(recordable: @article)
    sign_in_as users(:two)
  end

  test "create allows bucket admins to publish the recording" do
    add_current_membership(role: :admin)
    refute @recording.published?

    post recording_publication_path(@recording)

    @recording.reload
    assert @recording.published?
    assert_redirected_to @recording
  end

  test "create forbids non-admin bucket members" do
    sign_in_as users(:two)
    add_current_membership(user: users(:two), role: :editor)

    post recording_publication_path(@recording)

    assert_response :forbidden
    refute @recording.reload.published?
  end

  test "create forbids recordables without a publication policy" do
    comment_recording = @recording.children.create!(recordable: Comment.new(body: "Test comment"))
    add_current_membership(role: :admin)

    post recording_publication_path(comment_recording)

    assert_response :forbidden
    refute comment_recording.reload.published?
  end

  test "create responds with turbo_stream" do
    add_current_membership(role: :admin)

    post recording_publication_path(@recording), as: :turbo_stream

    assert_response :success
    assert_match "turbo-stream", response.body
  end

  test "destroy allows bucket admins to unpublish the recording" do
    add_current_membership(role: :admin)
    @recording.publish!
    assert @recording.published?

    delete recording_publication_path(@recording)

    @recording.reload
    refute @recording.published?
    assert_redirected_to @recording
  end

  test "destroy forbids non-admin bucket members" do
    sign_in_as users(:two)
    add_current_membership(user: users(:two), role: :editor)
    @recording.publish!

    delete recording_publication_path(@recording)

    assert_response :forbidden
    assert @recording.reload.published?
  end

  test "destroy responds with turbo_stream" do
    add_current_membership(role: :admin)
    @recording.publish!

    delete recording_publication_path(@recording), as: :turbo_stream

    assert_response :success
    assert_match "turbo-stream", response.body
  end

  private

  def add_current_membership(role:, user: users(:two))
    Membership.create!(person: user.person, bucket: Current.bucket, role:)
  end
end
