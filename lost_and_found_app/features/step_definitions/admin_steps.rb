
When (/^I publish announcement "(.*)"$/) do |content|
  visit admin_announcements_path
  fill_in "New announcement", with: content
  click_button "Publish announcement"
end

When (/^I create facility "(.*)" at "(.*)"$/) do |name, location|
  visit new_facility_path
  fill_in "Name", with: name
  fill_in "Location", with: location
  click_button "Create Facility"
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
