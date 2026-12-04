Given (/^I am not logged in$/) do
  logout(:user) if respond_to?(:logout)
end

Given (/^I am logged in as "(.*)"$/) do |email|
  user = User.find_by!(email: email)
  login_as(user, scope: :user)
end

When (/^I visit the items page$/) do
  visit items_path
end

Then (/^I should be on the login page$/) do
  expect(page).to have_current_path(new_user_session_path)
end

When (/^I try to visit account of "(.*)"$/) do |email|
  user = User.find_by!(email: email)
  visit user_path(user)
end

Then (/^I should be redirected to the home page$/) do
  expect(page).to have_current_path(root_path)
end

Then (/^I should see that the info cannot be edited$/) do
  expect(page).to have_content("You cannot edit other users' info")
end