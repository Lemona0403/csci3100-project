Feature: Admin action

  Background:
    Given admin "admin@example.com" exists
    And general user "user1@example.com" exists
    And facility "University Library" exists
    And facility "University Sport Centre" exists
    And available item "Blue Hoodie" exists at "University Library"
    And available item "Sports Towel" exists at "University Sport Centre"

  Scenario: Admin can create a facility
    Given I am logged in as "admin@example.com"
    When I create facility "New Facility" at "New Location"
    Then I should see "New Facility"

  Scenario: Admin can create staff for a facility
    Given I am logged in as "admin@example.com"
    When I create staff "staff.new@example.com" for "University Library"
    Then staff "staff.new@example.com" should belong to "University Library"

  Scenario: Admin can publish an announcement
    Given I am logged in as "admin@example.com"
    When I publish announcement "New Announcement"
    Then I should see "New Announcement"

  Scenario: Admin can delete an announcement
    Given I am logged in as "admin@example.com"
    When I publish announcement "Temporary Announcement"
    And I delete announcement "Temporary Announcement"
    Then announcement "Temporary Announcement" should not exist

  Scenario: Admin receives validation feedback for a blank announcement
    Given I am logged in as "admin@example.com"
    When I submit a blank announcement
    Then I should see "Content can't be blank"

  Scenario: Admin can see items from all facilities
    Given I am logged in as "admin@example.com"
    When I visit the items page
    Then I should see item "Blue Hoodie"
    And I should see item "Sports Towel"

  Scenario: Admin cannot create items
    Given I am logged in as "admin@example.com"
    When I visit the items page
    Then I should not see "New item"
    When I try to open the new item page
    Then I should be redirected to the home page

  Scenario: Admin can update and delete an unused facility
    Given I am logged in as "admin@example.com"
    And facility "Temporary Facility" exists
    When I update facility "Temporary Facility" location to "Updated location"
    Then facility "Temporary Facility" should have location "Updated location"
    When I delete facility "Temporary Facility"
    Then facility "Temporary Facility" should not exist

  Scenario: Admin cannot delete a facility with records
    Given I am logged in as "admin@example.com"
    When I try to delete facility "University Library"
    Then I should see "items"

  Scenario: Admin cannot create duplicate staff accounts
    Given staff "staff.ulib@example.com" belongs to "University Library"
    And I am logged in as "admin@example.com"
    When I create staff "staff.ulib@example.com" for "University Library"
    Then I should see "Email has already been taken"

  Scenario: Admin can delete a general user account
    Given I am logged in as "admin@example.com"
    When I delete user "user1@example.com"
    Then user "user1@example.com" should not exist