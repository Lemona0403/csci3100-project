
When (/^I publish announcement "(.*)"$/) do |content|
  visit admin_announcements_path
  fill_in "New announcement", with: content
  click_button "Publish announcement"
end

When (/^I submit a blank announcement$/) do
  visit admin_announcements_path
  fill_in "New announcement", with: ""
  click_button "Publish announcement"
end

When (/^I delete announcement "(.*)"$/) do |content|
  announcement = Announcement.find_by!(content: content)
  visit admin_announcements_path
  within("#announcement_#{announcement.id}") do
    click_button "Delete announcement"
  end
end

Then (/^announcement "(.*)" should not exist$/) do |content|
  expect(Announcement.exists?(content: content)).to be false
end

When (/^I create facility "(.*)" at "(.*)"$/) do |name, location|
  visit new_facility_path
  fill_in "Name", with: name
  fill_in "Location", with: location
  click_button "Create Facility"
end

When (/^I update facility "(.*)" location to "(.*)"$/) do |name, location|
  facility = Facility.find_by!(name: name)
  visit edit_facility_path(facility)
  fill_in "Location", with: location
  click_button "Update Facility"
end

Then (/^facility "(.*)" should have location "(.*)"$/) do |name, location|
  expect(Facility.find_by!(name: name).location).to eq(location)
end

When (/^I delete facility "(.*)"$/) do |name|
  facility = Facility.find_by!(name: name)
  visit facility_path(facility)
  click_button "Destroy this facility"
end

Then (/^facility "(.*)" should not exist$/) do |name|
  expect(Facility.exists?(name: name)).to be false
end

When (/^I try to delete facility "(.*)"$/) do |name|
  facility = Facility.find_by!(name: name)
  visit facility_path(facility)
  click_button "Destroy this facility"
end

When (/^I try to open the new item page$/) do
  visit new_item_path
end

When (/^I delete user "(.*)"$/) do |email|
  user = User.find_by!(email: email)
  visit users_path
  find("form[action='#{user_path(user)}'] button").click
end

Then (/^user "(.*)" should not exist$/) do |email|
  expect(User.exists?(email: email)).to be false
end

When (/^I create staff "(.*)" for "(.*)"$/) do |email, facility_name|
  visit new_admin_staff_path
  fill_in "Email", with: email
  fill_in "Name", with: "Staff #{email}"
  fill_in "Password", with: "ABCabc123!@#"
  fill_in "Password confirmation", with: "ABCabc123!@#"
  select facility_name, from: "Facility"
  click_button "Create staff"
end

Then (/^staff "(.*)" should belong to "(.*)"$/) do |email, facility_name|
  user = User.find_by!(email: email)
  expect(user).to be_staff
  expect(user.facility.name).to eq(facility_name)
end

Then (/^I should see "(.*)"$/) do |text|
  expect(page).to have_content(text)
end

Then (/^I should not see "(.*)"$/) do |text|
  expect(page).not_to have_content(text)
end
