require "rails_helper"

RSpec.describe "Admin staff management", type: :request do
  include Devise::Test::IntegrationHelpers

  let(:facility) { create(:facility, name: "University Library") }

  describe "GET /admin/staff" do
    it "redirects admins to the admin-only users list" do
      sign_in create(:user, role: :admin, facility: nil)

      get admin_staff_index_path

      expect(response).to redirect_to(users_path)
    end
  end

  describe "GET /admin/staff/new" do
    it "redirects guests to sign in" do
      get new_admin_staff_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not allow guests to create staff accounts" do
      expect do
        post admin_staff_index_path, params: { user: { email: "guest@example.com" } }
      end.not_to change(User, :count)

      expect(response).to redirect_to(new_user_session_path)
    end

    it "denies general users and staff" do
      [create(:user, :general), create(:user, :staff)].each do |user|
        sign_in user
        get new_admin_staff_path

        expect(response).to redirect_to(root_path)

        expect do
          post admin_staff_index_path, params: { user: { email: "unauthorized@example.com" } }
        end.not_to change(User, :count)
        expect(response).to redirect_to(root_path)

        sign_out user
      end
    end

    it "allows admins to open the form and see facilities" do
      admin = create(:user, role: :admin, facility: nil)
      first_facility = facility
      second_facility = create(:facility, name: "Sport Centre")
      sign_in admin

      get new_admin_staff_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create staff", first_facility.name, second_facility.name)
    end
  end

  describe "POST /admin/staff" do
    let(:admin) { create(:user, role: :admin, facility: nil) }

    let(:valid_staff_params) do
      {
        email: "new.staff@example.com",
        name: "New Staff",
        password: "ABCabc123!@#",
        password_confirmation: "ABCabc123!@#",
        facility_id: facility.id
      }
    end

    before { sign_in admin }

    it "creates a staff account with the selected facility" do
      expect do
        post admin_staff_index_path, params: { user: valid_staff_params }
      end.to change(User, :count).by(1)

      staff = User.find_by!(email: valid_staff_params[:email])
      expect(staff).to be_staff
      expect(staff.facility).to eq(facility)
      expect(response).to redirect_to(admin_staff_index_path)
    end

    it "does not allow the submitted role to elevate the new account to admin" do
      post admin_staff_index_path,
           params: { user: valid_staff_params.merge(role: "admin") }

      staff = User.find_by!(email: valid_staff_params[:email])
      expect(staff).to be_staff
      expect(response).to redirect_to(admin_staff_index_path)
    end

    it "renders validation errors when required fields are missing" do
      expect do
        post admin_staff_index_path,
             params: { user: { email: "", name: "", password: "", facility_id: "" } }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Email can&#39;t be blank", "Name can&#39;t be blank",
                                       "Password can&#39;t be blank", "Facility can&#39;t be blank")
    end

    it "renders a validation error for a duplicate email" do
      create(:user, :general, email: valid_staff_params[:email])

      expect do
        post admin_staff_index_path, params: { user: valid_staff_params }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Email has already been taken")
    end

    it "renders a validation error for a duplicate name" do
      create(:user, :general, name: valid_staff_params[:name])

      expect do
        post admin_staff_index_path, params: { user: valid_staff_params }
      end.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Name has already been taken")
    end
  end
end
