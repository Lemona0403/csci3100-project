require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get home_index_url
    assert_response :success
  end

  test "shows the item claim process in order" do
    get root_url

    assert_response :success
    assert_select "details.claim-process:not([open])"
    assert_select "details.claim-process > summary", text: /How the claim process works/
    assert_select ".claim-process li", count: 5
    assert_select ".claim-process li strong", text: "Browse items"
    assert_select ".claim-process li strong", text: "Submit a claim"
    assert_select ".claim-process li strong", text: "Staff reviews your claim"
    assert_select ".claim-process li strong", text: "Visit the facility to collect the item"
    assert_select ".claim-process li strong", text: "Staff records the decision"
  end

  test "shows an empty state when there are no announcements" do
    get root_url

    assert_response :success
    assert_select ".announcements", text: /No announcement yet\./
  end

  test "shows announcements newest first" do
    older = Announcement.create!(content: "Older announcement")
    newer = Announcement.create!(content: "Newer announcement")
    older.update_column(:created_at, 2.days.ago)
    newer.update_column(:created_at, 1.day.ago)

    get root_url

    assert_response :success
    assert_operator response.body.index("Newer announcement"), :<, response.body.index("Older announcement")
  end

  test "shows the announcements disclosure collapsed on the homepage" do
    Announcement.create!(content: "Library hours update")

    get root_url

    assert_select "details.announcements:not([open])"
    assert_select "details.announcements > summary", text: "Announcements"
    assert_select "details.announcements article.announcement", count: 1
  end

  test "homepage does not expose announcement management controls" do
    sign_in users(:admin)
    get root_url
    assert_select "form[action='#{admin_announcements_path}']", count: 0
    assert_select "button", text: "Delete announcement", count: 0
  end
end
