require "rails_helper"

RSpec.describe FacilitiesController, type: :controller do
  it "allows admin to view facilities" do
    facility1 = create(:facility)
    facility2 = create(:facility)
    sign_in create(:user, :admin)

    get :index
    expect(response).to have_http_status(:ok)
    expect(assigns(:facilities)).to include(facility1)
    expect(assigns(:facilities)).to include(facility2)
  end

  it "allows admin to show and edit facility" do
    facility = create(:facility)
    sign_in admin = create(:user, :admin)

    get :show, params: { id: facility.id }
    expect(response).to have_http_status(:ok)
    get :edit, params: { id: facility.id }
    expect(response).to have_http_status(:ok)
  end

  it "allows admin to create a facility" do
    sign_in create(:user, :admin)
    expect {
      post :create, params: { facility: { name: "New Hall", location: "Campus" } }
    }.to change(Facility, :count).by(1)
    expect(response).to redirect_to(Facility.last) 
  end

  it "rejects invalid create" do
    sign_in create(:user, :admin)
    post :create, params: { facility: { name: "", location: "" } }
    expect(response).to have_http_status(:unprocessable_content)
  end

  it "allows admin to update a facility" do
    facility = create(:facility)
    sign_in create(:user, :admin)

    patch :update, params: { id: facility.id, facility: { location: "Updated" } }
    expect(facility.reload.location).to eq("Updated")
  end
  it "allows admin destroy a facility" do
    facility = create(:facility)
    sign_in create(:user, :admin)

    expect { delete :destroy, params: { id: facility.id } }.to change(Facility, :count).by(-1)
  end

  it "blocks non-admin" do
    sign_in create(:user, :staff)
    get :index
    expect(response).to redirect_to(root_path)

    sign_in create(:user, :general)
    get :index
    expect(response).to redirect_to(root_path)
  end

end