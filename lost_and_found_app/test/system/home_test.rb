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

  test "policies and key contacts are hidden until their sections are opened" do
    visit root_url

    assert_no_text "Lost items are typically kept at the service counter"
    find("summary", text: "Policies").click
    assert_text "Lost items are typically kept at the service counter for 7 days."

    assert_no_text "Receives unclaimed items from the Library"
    find("summary", text: "Key Contacts").click
    assert_text "Receives unclaimed items from the Library and Sport Centre"
    assert_link "admin@example.com", href: "mailto:admin@example.com"
    assert_link "3943 7999", href: "tel:+85239437999"
    assert_link "2603 6776", href: "tel:+85226036776"
  end

  test "non-admin does not see announcement management link" do
    sign_in_as(users(:one))

    assert_no_link "Manage announcements"
  end

  test "homepage does not show a Browse items link to signed-in users" do
    sign_in_as(users(:one))

    assert_no_link "Browse items"
    assert_link "Items", href: items_path
  end
end
