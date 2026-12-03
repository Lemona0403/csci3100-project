class Admin::AnnouncementsController < ApplicationController
  before_action :require_login
  before_action :require_admin
  before_action :set_announcement, only: :destroy

  def index
    @announcements = Announcement.published
    @announcement = Announcement.new
  end

  def create
    @announcement = Announcement.new(announcement_params)

    current_user.with_lock { @announcement.save }

    if @announcement.persisted?
      redirect_to admin_announcements_path, notice: "Announcement was published."
    else
      redirect_to admin_announcements_path, alert: @announcement.errors.full_messages.to_sentence
    end
  end

  def destroy
    @announcement.destroy!
    redirect_to admin_announcements_path, notice: "Announcement was deleted.", status: :see_other
  end

  private

  def set_announcement
    @announcement = Announcement.find(params[:id])
  end

  def announcement_params
    params.require(:announcement).permit(:content)
  end
end
