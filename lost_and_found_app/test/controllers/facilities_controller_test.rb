require "test_helper"

class FacilitiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @facility = facilities(:one)
    sign_in users(:admin)
  end

  test "should get index" do
    get facilities_url
    assert_response :success
  end

  test "should get new" do
    get new_facility_url
    assert_response :success
  end

  test "should create facility" do
    assert_difference("Facility.count") do
      post facilities_url, params: { facility: { location: "North campus", name: "North Library" } }
    end

    assert_redirected_to facility_url(Facility.last)
  end

  test "rejects a facility without a location" do
    assert_no_difference("Facility.count") do
      post facilities_url, params: { facility: { location: "", name: "North Library" } }
    end

    assert_response :unprocessable_content
    assert_includes response.body, "Location"
    assert_includes response.body, "be blank"
  end

  test "rejects a facility update without a location" do
    patch facility_url(@facility), params: {
      facility: { location: "", name: @facility.name }
    }

    assert_response :unprocessable_content
    assert_equal "Main campus", @facility.reload.location
    assert_includes response.body, "Location"
    assert_includes response.body, "be blank"
  end

  test "rejects duplicate facility names" do
    assert_no_difference("Facility.count") do
      post facilities_url, params: {
        facility: { location: "Another campus", name: @facility.name }
      }
    end

    assert_response :unprocessable_content
    assert_includes response.body, "Name has already been taken"
  end

  test "rejects updating a facility to a duplicate name" do
    patch facility_url(@facility), params: {
      facility: { location: "Updated location", name: facilities(:two).name }
    }

    assert_response :unprocessable_content
    assert_equal "Main Library", @facility.reload.name
    assert_includes response.body, "Name has already been taken"
  end

  test "should show facility" do
    get facility_url(@facility)
    assert_response :success
  end

  test "should get edit" do
    get edit_facility_url(@facility)
    assert_response :success
  end

  test "should update facility" do
    patch facility_url(@facility), params: { facility: { location: "Updated location", name: @facility.name } }
    assert_redirected_to facility_url(@facility)
  end

  test "should destroy facility" do
    assert_difference("Facility.count", -1) do
      delete facility_url(@facility)
    end

    assert_redirected_to facilities_url
  end

  test "does not destroy a facility with associated items" do
    @facility.items.create!(
      title: "Stored item",
      description: "An item held at this facility",
      category: :clothing,
      status: :available,
      date_found: Time.current
    )

    assert_no_difference("Facility.count") do
      delete facility_url(@facility)
    end

    assert_redirected_to facility_url(@facility)
    assert_match(/items?/, flash[:alert])
  end
end
