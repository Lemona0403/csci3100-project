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
end
