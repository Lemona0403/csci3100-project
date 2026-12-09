require "rails_helper"

RSpec.describe UsersController, type: :controller do
  describe "Access of admin" do
    it "allows admin to show all users" do
      sign_in create(:user, :admin)
      get :index
      expect(response).to have_http_status(:ok)
    end

    it "restricts admin from destroying his account" do
      admin = create(:user, :admin)
      sign_in admin
      delete :destroy, params: { id: admin.id }
      expect(User.exists?(admin.id)).to be(true)
      expect(response).to redirect_to(admin)
    end
  end

  describe "Access of non-admin" do
    it "disallows non-admin to show all users" do
      sign_in create(:user, :staff)
      get :index
      expect(response).to redirect_to(root_path)
 
      sign_in create(:user, :general)
      get :index
      expect(response).to redirect_to(root_path)
    end

    it "allows to user view and update own account" do
      general = create(:user, :general)
      sign_in general
      get :show, params: { id: general.id }
      expect(response).to have_http_status(:ok)

      get :edit, params: { id: general.id }
      expect(response).to have_http_status(:ok)

      patch :update, params: { id: general.id, user: { name: "New" } }
      expect(general.reload.name).to eq("New")
      expect(response).to redirect_to(general)
    end

    it "updates profile fields when password inputs are left blank" do
      general = create(:user, :general)
      sign_in general

      patch :update, params: {
        id: general.id,
        user: { name: "Updated name", password: "", password_confirmation: "" }
      }

      expect(general.reload.name).to eq("Updated name")
      expect(response).to redirect_to(general)
    end

    it "restricts user from editing another user" do
      user1 = create(:user, :general)
      user2 = create(:user, :general)
      sign_in user1
      get :edit, params: { id: user2.id }
      expect(response).to redirect_to(root_path)
    end

    it "allows user to destroy own account" do
      general = create(:user, :general)
      sign_in general
      expect {
        delete :destroy, params: { id: general.id }
      }.to change(User, :count).by(-1)
      expect(response).to redirect_to(root_path)
    end
  end
end