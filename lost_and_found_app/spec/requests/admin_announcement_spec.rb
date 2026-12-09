require "rails_helper"

RSpec.describe "Admin announcement management", type: :request do
  it "blocks non-admin from announcement" do
    sign_in create(:user, :general)
    get admin_announcements_path
    expect(response).to redirect_to(root_path)
  end

  it "lists announcements for admin" do
    sign_in create(:user, :admin)
    get admin_announcements_path
    expect(response).to have_http_status(:ok)
  end

  it "publishes an announcement" do
    sign_in create(:user, :admin)

    expect do
      post admin_announcements_path, params: { announcement: { content: "Library closes early" } }
    end.to change(Announcement, :count).by(1)

    expect(response).to redirect_to(admin_announcements_path)
    expect(flash[:notice]).to eq("Announcement was published.")
  end

  it "reports validation errors when an announcement is blank" do
    sign_in create(:user, :admin)

    expect do
      post admin_announcements_path, params: { announcement: { content: "" } }
    end.not_to change(Announcement, :count)

    expect(response).to redirect_to(admin_announcements_path)
    expect(flash[:alert]).to include("Content can't be blank")
  end

  it "deletes an announcement" do
    sign_in create(:user, :admin)
    announcement = Announcement.create!(content: "Expired notice")

    expect do
      delete admin_announcement_path(announcement)
    end.to change(Announcement, :count).by(-1)

    expect(response).to redirect_to(admin_announcements_path)
    expect(flash[:notice]).to eq("Announcement was deleted.")
  end

end