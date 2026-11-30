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
end
