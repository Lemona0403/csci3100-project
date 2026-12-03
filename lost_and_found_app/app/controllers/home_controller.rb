class HomeController < ApplicationController
  def index
    @announcements = Announcement.published
  end
end
