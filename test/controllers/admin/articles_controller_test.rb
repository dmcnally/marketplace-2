require "test_helper"

module Admin
  class ArticlesControllerTest < ActionDispatch::IntegrationTest
    test "index lists current bucket articles with title and first body line" do
      user = users(:two)
      bucket = buckets(:default)
      Membership.create!(person: user.person, bucket:, role: :admin)
      Current.person = user.person

      older_recording = bucket.recordings.create!(
        recordable: Article.new(title: "Older Article", body: "Older first line\nOlder second line")
      )
      newer_recording = bucket.recordings.create!(
        recordable: Article.new(title: "Newer Article", body: "\nNewer first line\nNewer second line")
      )
      discarded_recording = bucket.recordings.create!(
        recordable: Article.new(title: "Discarded Article", body: "Discarded first line")
      )
      discarded_recording.discard!
      other_bucket = Bucket.create!(name: "Other")
      other_bucket.recordings.create!(
        recordable: Article.new(title: "Other Bucket Article", body: "Other first line")
      )
      sign_in_as user

      get admin_articles_path

      assert_response :success
      assert_select "h1", "Articles"
      assert_select ".management-sidebar__link--active", "Articles"
      assert_select ".admin-article-list__item", count: 2
      assert_select ".admin-article-list__item:first-child .admin-article-list__title", "Newer Article"
      assert_select ".admin-article-list__item:first-child .admin-article-list__summary", "Newer first line"
      assert_select "a[href='#{article_path(newer_recording)}']", "Newer Article"
      assert_select "a[href='#{article_path(older_recording)}']", "Older Article"
      assert_select ".admin-article-list__summary", text: /Newer second line/, count: 0
      assert_select ".admin-article-list__title", text: "Discarded Article", count: 0
      assert_select ".admin-article-list__title", text: "Other Bucket Article", count: 0
    end

    test "index renders an empty state" do
      user = users(:two)
      Membership.create!(person: user.person, bucket: buckets(:default), role: :admin)
      sign_in_as user

      get admin_articles_path

      assert_response :success
      assert_select ".empty-state__message", "No articles yet."
    end

    test "index redirects guests to sign in" do
      get admin_articles_path

      assert_redirected_to new_session_path
    end

    test "index forbids signed-in non-admins" do
      user = users(:two)
      Membership.create!(person: user.person, bucket: buckets(:default), role: :viewer)
      sign_in_as user

      get admin_articles_path

      assert_response :forbidden
    end
  end
end
