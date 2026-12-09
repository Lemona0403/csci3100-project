require "rails_helper"

RSpec.describe ItemsController, type: :controller do
  it "assigns all items for admin" do
    facility1 = create(:facility)
    facility2 = create(:facility)
    a = create(:item, facility: facility1)
    b = create(:item, facility: facility2)
    sign_in create(:user, :admin)
    get :index
    expect(assigns(:items)).to include(a, b)
  end

  describe "Access limit on item" do
    it "assigns available items for general users" do
      visible = create(:item, title: "Visible", status: :available)
      hidden = build(:item, title: "Hidden", status: :claim_pending)
      hidden.save!(validate: false)

      sign_in create(:user, :general)
      get :index
      expect(response).to have_http_status(:ok)
      expect(assigns(:items)).to include(visible)
      expect(assigns(:items)).not_to include(hidden)
    end

    it "blocks general from non-available item" do
      facility = create(:facility)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)

      sign_in create(:user, :general)
      get :show, params: { id: item.id }
      expect(response).to redirect_to(items_path)
    end

    it "filters by keyword for users" do
      hoodie = create(:item, title: "Blue Hoodie", status: :available)
      usb = create(:item, title: "USB Drive", status: :available)

      sign_in create(:user, :general)
      get :index, params: { query: "Hoodie" }
      expect(response).to have_http_status(:ok)
      expect(assigns(:items)).to include(hoodie)
      expect(assigns(:items)).not_to include(usb)
    end

    it "filters items by a valid date-found range" do
      matching = create(:item, title: "Matching", date_found: Time.zone.local(2026, 1, 10, 12))
      outside_range = create(:item, title: "Outside", date_found: Time.zone.local(2026, 1, 11, 12))

      sign_in create(:user, :general)
      get :index, params: { date_from: "2026-01-10", date_to: "2026-01-10" }

      expect(response).to have_http_status(:ok)
      expect(assigns(:items)).to include(matching)
      expect(assigns(:items)).not_to include(outside_range)
    end

    it "assigns only items under same facility for staff" do
      lib = create(:facility)
      sport = create(:facility)
      item_a = create(:item, title: "A", facility: lib)
      item_b = create(:item, title: "B", facility: sport)

      sign_in create(:user, :staff, facility: lib)
      get :index
      expect(response).to have_http_status(:ok)
      expect(assigns(:items)).to include(item_a)
      expect(assigns(:items)).not_to include(item_b)
    end

    it "blocks staff from other facility item" do
      facility1 = create(:facility)
      facility2 = create(:facility)
      item = create(:item, facility: facility2)

      sign_in create(:user, :staff, facility: facility1)
      get :show, params: { id: item.id }
      expect(response).to redirect_to(items_path)
    end
  end

  describe "Staff actions on items" do
    it "allows staff to create item for own facility" do
      facility = create(:facility)
      sign_in create(:user, :staff, facility: facility)
      expect {
        post :create, params: {
          item: {
            title: "New", description: "New", category: :others,
            date_found: "2026-01-01 10:00"
          }
        }
      }.to change(Item, :count).by(1)
      expect(Item.last.facility_id).to eq(facility.id)
      expect(Item.last).to be_available
    end

    it "allows staff to update and destroy item for own facility" do
      facility = create(:facility)
      sign_in create(:user, :staff, facility: facility)
      item = create(:item, facility: facility, title: "Old")
      patch :update, params: { id: item.id, item: { title: "New" } }
      expect(item.reload.title).to eq("New")
      delete :destroy, params: { id: item.id }
      expect(Item.exists?(item.id)).to be(false)
    end
  end

end