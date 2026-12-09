Feature: Simple action of general users and staff

  Background:
    Given facility "University Library" exists
    And staff "staff.ulib@example.com" belongs to "University Library"
    And general user "user1@example.com" exists
    And general user "user2@example.com" exists
    And available item "Blue Hoodie" exists at "University Library"
    And available item "Yellow Cap" exists at "University Library"

  Scenario: General user can search items by keyword
    Given I am logged in as "user1@example.com"
    When I search items with "Hoodie"
    Then I should see item "Blue Hoodie"
    And I should not see item "Yellow Cap"

  Scenario: General user can open own account settings
    Given I am logged in as "user1@example.com"
    When I try to visit account of "user1@example.com"
    Then I should see "user1@example.com"

  Scenario: Staff can create an item for their facility
    Given I am logged in as "staff.ulib@example.com"
    When I create item "New item" at my facility
    Then I should see item "New item"
    And item "New item" should have status "available"

  Scenario: Staff can update an item's description
    Given I am logged in as "staff.ulib@example.com"
    When I update item "Yellow Cap" description to "Updated item description"
    Then item "Yellow Cap" should have description "Updated item description"

  Scenario: Staff receive validation errors for an invalid item update
    Given I am logged in as "staff.ulib@example.com"
    When I clear the title for item "Yellow Cap"
    Then I should see "Title can't be blank"