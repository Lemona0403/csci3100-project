require "application_system_test_case"

class HomeTest < ApplicationSystemTestCase
  test "claim process steps are hidden until expanded" do
    visit root_url

    assert_no_text "Browse items"
    find("summary", text: "How the claim process works").click

    assert_text "Browse items"
    assert_text "Staff records the decision"

    find("summary", text: "How the claim process works").click

    assert_no_text "Staff records the decision"
  end

  test "admin can publish and delete announcements" do
    sign_in_as(users(:admin))
    click_link "Manage announcements"

    fill_in "New announcement", with: "Library closes early today."
    click_button "Publish announcement"

    assert_text "Library closes early today."
    assert_selector "article.announcement"

    click_button "Delete announcement"

    assert_text "No announcements yet."
  end

  test "announcement disclosure is collapsed until opened" do
    Announcement.create!(content: "Library hours update")
    visit root_url

    assert_no_text "Library hours update"
    find("summary", text: "Announcements").click
    assert_text "Library hours update"
  end

  test "non-admin does not see announcement management link" do
    sign_in_as(users(:one))

    assert_no_link "Manage announcements"
  end
end
