require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get home_index_url
    assert_response :success
    assert_select "title", "CUHK Lost & Found"
  end

  test "shows the item claim process in order" do
    get root_url

    assert_response :success
    assert_select "details.claim-process:not([open])"
    assert_select "details.claim-process > summary", text: /How the claim process works/
    assert_select ".claim-process > ol li", count: 5
    assert_select ".claim-process > ol li strong", text: "Browse items"
    assert_select ".claim-process > ol li strong", text: "Submit a claim"
    assert_select ".claim-process > ol li strong", text: "Staff reviews your claim"
    assert_select ".claim-process > ol li strong", text: "Visit the facility to collect the item"
    assert_select ".claim-process > ol li strong", text: "Staff records the decision"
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

  test "renders announcement publication timestamps in Hong Kong time" do
    announcement = Announcement.create!(content: "Local publication time")
    announcement.update_column(:created_at, Time.utc(2026, 12, 9, 14, 0, 0))

    get root_url

    assert_response :success
    assert_includes response.body, "2026-12-09 22:00"
  end

  test "shows the announcements disclosure collapsed on the homepage" do
    Announcement.create!(content: "Library hours update")

    get root_url

    assert_select "details.announcements:not([open])"
    assert_select "details.announcements > summary", text: "Announcements"
    assert_select "details.announcements article.announcement", count: 1
  end

  test "shows policies and key contacts in collapsed disclosures" do
    get root_url

    assert_select "details.homepage-policies:not([open]) > summary", text: "Policies"
    assert_select "details.homepage-policies li", count: 3
    assert_select "details.homepage-policies li",
                  text: /This app currently covers only libraries and the Sport Centre/
    assert_select "details.key-contacts:not([open]) > summary", text: "Key Contacts"
    assert_select "details.key-contacts li", count: 4
    assert_select "details.key-contacts a[href='mailto:admin@example.com']"
    assert_select "details.key-contacts a[href='tel:+85212345678']", text: "1234 5678"
    assert_select "details.key-contacts a[href='tel:+85287654321']", text: "8765 4321"
  end

  test "homepage does not expose announcement management controls" do
    sign_in users(:admin)
    get root_url
    assert_select "form[action='#{admin_announcements_path}']", count: 0
    assert_select "button", text: "Delete announcement", count: 0
  end
end
