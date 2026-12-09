require "application_system_test_case"

class UsersTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
  end

  test "visiting the index" do
    sign_in_as(users(:admin))
    visit users_url
    assert_selector "h1", text: "Users"
  end

  test "login password visibility can be toggled" do
    visit new_user_session_url
    assert_link "Back to homepage", href: root_path

    assert_selector ".remember-me-field"
    assert_equal "flex",
                 page.evaluate_script("getComputedStyle(document.querySelector('.remember-me-field')).display")
    assert_selector ".remember-me-field input#user_remember_me + label[for='user_remember_me']",
                    text: "Remember me"
    assert_selector "input#user_password[type='password']"
    click_button "Show password"
    assert_selector "input#user_password[type='text']"
    assert_button "Hide password"

    click_button "Hide password"
    assert_selector "input#user_password[type='password']"
  end

  test "should log in" do
    visit new_user_session_url
    fill_in "Email", with: @user.email
    fill_in "Password", with: "password"
    click_button "Log in"

    assert_text "Signed in as #{@user.name}"
  end

  test "sign up page links back to homepage" do
    visit new_user_registration_url

    click_link "Back to homepage"

    assert_current_path root_path
    assert_selector "h1", text: "CUHK Lost & Found"
  end

  test "forgot password page directs users to email the admin" do
    visit new_user_session_url
    click_link "Forgot your password?"

    assert_text "Please email admin@example.com"
    assert_text "include your account name and registered email"
    assert_text "Do not send a new password by email."
    assert_link "admin@example.com", href: "mailto:admin@example.com"
    assert_no_button "Send me password reset instructions"
  end

  test "account information and navigation actions are in separate rows" do
    sign_in_as(users(:staff))

    assert_selector "header nav > .nav-account-info"
    assert_selector "header nav > .nav-actions"
    assert_text "Facility: #{users(:staff).facility.name}"
  end

  test "admin cannot see user edit or destroy buttons" do
    sign_in_as(users(:admin))
    visit user_url(users(:admin))

    assert_no_link "Edit this user"
    assert_no_button "Destroy this user"
  end

  test "admin can delete another user from the users list" do
    target_user = users(:two)
    sign_in_as(users(:admin))
    visit users_url

    find("form[action='#{user_path(target_user)}'] button").click

    assert_text "User was successfully destroyed"
    assert_not User.exists?(target_user.id)
    assert_predicate items(:two).reload, :available?
  end

  test "non-admin can see user edit and destroy buttons" do
    sign_in_as(@user)
    visit user_url(@user)

    assert_link "Edit this user"
    assert_button "Destroy this user"
    assert_no_link "Back to users"
  end

  test "back from user edit returns to account settings" do
    sign_in_as(@user)
    visit edit_user_path(@user)

    click_link "Back to account settings"

    assert_current_path user_path(@user)
    assert_text @user.email
    assert_no_text "Admin access only."
  end

  test "should create user" do
    visit new_user_registration_url

    fill_in "Email", with: "system-created@example.com"
    fill_in "Name", with: "System Created User"
    fill_in "Password", with: "Password123!"
    fill_in "Password confirmation", with: "Password123!"
    click_button "Sign up"

    assert_text "Signed in as System Created User"
    assert_equal "general", User.find_by!(email: "system-created@example.com").role
  end

  test "should update User" do
    sign_in_as(@user)
    visit user_url(@user)
    click_on "Edit this user", match: :first

    assert_no_link "Show this user"
    assert_selector "input#user_password[type='password'][autocomplete='new-password']"
    assert_selector "input#user_password_confirmation[type='password'][autocomplete='new-password']"
    assert_selector "input#user_current_password[type='password'][autocomplete='current-password']"

    fill_in "Password", with: "NewPassword123!"
    fill_in "Password confirmation", with: "NewPassword123!"
    fill_in "Current password (required to change password)", with: "password"
    fill_in "Name", with: "Updated Test User"
    click_on "Update User"

    assert_text "You need to sign in or sign up before continuing."
    assert_equal "Updated Test User", @user.reload.name
    assert @user.valid_password?("NewPassword123!")
  end

  test "should destroy User" do
    sign_in_as(@user)
    visit user_url(@user)
    click_button "Destroy this user"

    assert_text "User was successfully destroyed"
  end
end
