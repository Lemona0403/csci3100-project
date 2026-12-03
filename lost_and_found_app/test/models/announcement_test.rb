require "test_helper"

class AnnouncementTest < ActiveSupport::TestCase
  test "requires announcement content" do
    announcement = Announcement.new(content: " ")

    assert_not announcement.valid?
    assert_includes announcement.errors[:content], "can't be blank"
  end

  test "rejects announcements after reaching the three-announcement limit" do
    Announcement::MAX_COUNT.times do |index|
      Announcement.create!(content: "Announcement #{index + 1}")
    end
    extra_announcement = Announcement.new(content: "One too many")

    assert_not extra_announcement.valid?
    assert_includes extra_announcement.errors[:base], "A maximum of 3 announcements can be active."
  end

  test "allows a new announcement after one is deleted" do
    announcements = Announcement::MAX_COUNT.times.map do |index|
      Announcement.create!(content: "Announcement #{index + 1}")
    end
    announcements.first.destroy!

    assert Announcement.create!(content: "Replacement announcement").persisted?
  end
end
