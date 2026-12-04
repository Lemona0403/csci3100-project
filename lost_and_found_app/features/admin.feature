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

  Scenario: Admin can see items from all facilities
    Given I am logged in as "admin@example.com"
    When I visit the items page
    Then I should see item "Blue Hoodie"
    And I should see item "Sports Towel"