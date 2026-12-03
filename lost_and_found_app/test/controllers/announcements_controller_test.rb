require "test_helper"

class AnnouncementsControllerTest < ActionDispatch::IntegrationTest
  test "admin can view the announcement management page" do
    sign_in users(:admin)

    get admin_announcements_url

    assert_response :success
    assert_select "h1", "Manage announcements"
    assert_select "form[action='#{admin_announcements_path}']"
  end

  test "management page hides publishing form at capacity and restores it after deletion" do
    sign_in users(:admin)
    announcements = Announcement::MAX_COUNT.times.map do |index|
      Announcement.create!(content: "Announcement #{index + 1}")
    end

    get admin_announcements_url
    assert_select "form[action='#{admin_announcements_path}']", count: 0

    delete admin_announcement_url(announcements.first)
    get admin_announcements_url

    assert_select "form[action='#{admin_announcements_path}']", count: 1
  end

  test "non-admin cannot view the announcement management page" do
    sign_in users(:one)

    get admin_announcements_url

    assert_redirected_to root_url
    assert_equal "Admin access only.", flash[:alert]
  end

  test "admin can create an announcement" do
    sign_in users(:admin)

    assert_difference("Announcement.count", 1) do
      post admin_announcements_url, params: { announcement: { content: "Library hours update" } }
    end

    assert_redirected_to admin_announcements_url
    assert_equal "Announcement was published.", flash[:notice]
  end

  test "admin cannot create more than three announcements" do
    sign_in users(:admin)
    Announcement::MAX_COUNT.times do |index|
      Announcement.create!(content: "Announcement #{index + 1}")
    end

    assert_no_difference("Announcement.count") do
      post admin_announcements_url, params: { announcement: { content: "Fourth announcement" } }
    end

    assert_redirected_to admin_announcements_url
    assert_includes flash[:alert], "A maximum of 3 announcements can be active."
  end

  test "non-admin cannot create an announcement" do
    sign_in users(:one)

    assert_no_difference("Announcement.count") do
      post admin_announcements_url, params: { announcement: { content: "Unauthorized" } }
    end

    assert_redirected_to root_url
    assert_equal "Admin access only.", flash[:alert]
  end

  test "admin can delete an announcement" do
    sign_in users(:admin)
    announcement = Announcement.create!(content: "Temporary update")

    assert_difference("Announcement.count", -1) do
      delete admin_announcement_url(announcement)
    end

    assert_redirected_to admin_announcements_url
    assert_equal "Announcement was deleted.", flash[:notice]
  end

  test "non-admin cannot delete an announcement" do
    sign_in users(:one)
    announcement = Announcement.create!(content: "Protected update")

    assert_no_difference("Announcement.count") do
      delete admin_announcement_url(announcement)
    end

    assert_redirected_to root_url
    assert_equal "Admin access only.", flash[:alert]
  end
end
