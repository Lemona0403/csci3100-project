require "application_system_test_case"
require "base64"
require "tempfile"

class ItemsTest < ApplicationSystemTestCase
  setup do
    @item = items(:one)
  end

  test "visiting the index" do
    sign_in_as(users(:staff))
    visit items_url
    assert_selector "h1", text: "Items"
  end

  test "date filters display an English date format" do
    sign_in_as(users(:staff))
    visit items_url

    assert_field "Found from", placeholder: "YYYY-MM-DD"
    assert_field "Found to", placeholder: "YYYY-MM-DD"
  end

  test "admin sees only second-page items after repeated refreshes" do
    sign_in_as(users(:admin))
    created_items = 12.times.map do |index|
      Item.create!(
        title: "Admin refresh pagination #{index}",
        description: "Pagination refresh test",
        category: :clothing,
        status: :available,
        date_found: Time.zone.local(2026, 12, 1) + index.minutes,
        facility: users(:staff).facility
      )
    end

    visit items_url(query: "Admin refresh pagination")
    click_link "Next →"

    expected_ids = created_items.first(2).reverse.map { |item| "item_#{item.id}" }
    assert_equal expected_ids, page.all("div[id^='item_']").map { |element| element[:id] }
    assert_equal 2, page.all("a", text: "Show this item").length

    2.times do
      page.refresh
      assert_equal expected_ids, page.all("div[id^='item_']").map { |element| element[:id] }
      assert_equal 2, page.all("a", text: "Show this item").length
    end
  end

  test "should create item" do
    sign_in_as(users(:staff))
    visit items_url
    click_link "New item", match: :first

    fill_in "Title", with: "System test item"
    fill_in "Description", with: "Created by a system test"
    assert_field "Category"
    find("#item_category").select("Water bottle")
    fill_in "Date found (YYYY-MM-DD HH:MM)", with: @item.date_found.strftime("%Y-%m-%d %H:%M")
    assert_field "Date found (YYYY-MM-DD HH:MM)", placeholder: "YYYY-MM-DD HH:MM"
    assert_text "No image selected"
    assert_text "Accepted formats: JPEG, PNG, and WebP. Maximum file size: 5 MB."

    Tempfile.create(["system-test-photo", ".png"]) do |photo|
      photo.binmode
      photo.write(Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jz8cAAAAASUVORK5CYII="))
      photo.flush
      attach_file "Choose image", photo.path

      assert_text File.basename(photo.path)
      assert_selector "img[alt='Selected photo preview']"
      click_on "Create Item"

      assert_text "Item was successfully created"
      assert_selector "img[alt='Photo of System test item']"
    end
  end

  test "should update Item" do
    sign_in_as(users(:staff))
    visit item_url(@item)
    click_on "Edit this item", match: :first

    find("#item_category").select(@item.category.humanize)
    fill_in "Date found (YYYY-MM-DD HH:MM)", with: @item.date_found.strftime("%Y-%m-%d %H:%M")
    fill_in "Description", with: @item.description
    fill_in "Title", with: "Updated system test item"
    click_on "Update Item"

    assert_text "Item was successfully updated"
  end

  test "should destroy Item" do
    sign_in_as(users(:staff))
    @item = Item.create!(
      title: "Disposable system test item",
      description: "Created for deletion",
      category: :clothing,
      status: :available,
      date_found: Time.current,
      facility: users(:staff).facility
    )

    visit item_url(@item)
    click_button "Destroy this item"

    assert_text "Item was successfully destroyed"
  end

  test "admin can destroy an item" do
    sign_in_as(users(:admin))
    visit item_url(@item)

    assert_button "Destroy this item"
    click_button "Destroy this item"

    assert_text "Item was successfully destroyed"
    assert_not Item.exists?(@item.id)
  end

  test "admin cannot see the new item link" do
    sign_in_as(users(:admin))
    visit items_url

    assert_no_link "New item"
  end
end
