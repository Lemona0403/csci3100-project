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

end