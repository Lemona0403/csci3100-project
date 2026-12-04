require "rails_helper"

RSpec.describe ClaimsController, type: :controller do
  describe "Access limit of claim" do
    it "assigns all claims for admin" do
      general = create(:user, :general)
      facility = create(:facility)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: general, facility: facility)

      sign_in create(:user, :admin)
      get :index
      expect(assigns(:claims)).to include(claim)
    end

    it "assigns all claims from same facility for staff" do
      general = create(:user, :general)
      facility = create(:facility)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: general, facility: facility)

      sign_in create(:user, :staff, facility: facility)
      get :index
      expect(assigns(:claims)).to include(claim)
    end

    it "cannot see other users' claims" do
      facility = create(:facility)
      user1 = create(:user, :general)
      user2 = create(:user, :general)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)
      user1_claim = create(:claim, item: item, user: user1, facility: facility)

      sign_in user2
      get :index
      expect(response).to have_http_status(:ok)
      expect(assigns(:claims)).not_to include(user1_claim)
      expect(assigns(:claims)).to be_empty
    end

    it "blocks viewing another user's claim by changing path" do
      user1 = create(:user, :general)
      user2 = create(:user, :general)
      facility = create(:facility)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: user1, facility: facility)

      sign_in user2
      get :show, params: { id: claim.id }
      expect(response).to redirect_to(claims_path)
    end

    it "blocks user to edit the claim" do
      general = create(:user, :general)
      staff = create(:user, :staff)
      admin = create(:user, :admin)
      facility = create(:facility)
      item = build(:item, :claim_pending, facility: facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: general, facility: facility)

      sign_in general
      get :edit, params: { id: claim.id }
      expect(response).to redirect_to(root_path)

      sign_in staff
      get :edit, params: { id: claim.id }
      expect(response).to redirect_to(root_path)
      
      sign_in admin
      get :edit, params: { id: claim.id }
      expect(response).to redirect_to(claim_path(claim))

    end
  end

  describe "Create claims" do
    it "calls submit_claim! on the item" do
      item = create(:item, status: :available)
      sign_in create(:user, :general)

      allow(Item).to receive(:find).and_return(item)
      expect(item).to receive(:submit_claim!)

      post :create, params: {
        item_id: item.id,
        claim: { contact_info: "1", message: "x" }
      }
    end

    it "creates pending claim and sets item to claim_pending" do
      item = create(:item, status: :available)
      sign_in create(:user, :general)

      expect {
        post :create, params: {
          item_id: item.id,
          claim: { contact_info: "1", message: "x" }
        }
      }.to change(Claim, :count).by(1)

      expect(Claim.last).to be_pending
      expect(item.reload).to be_claim_pending
      expect(response).to redirect_to(claim_path(Claim.last))
    end

    it "blocks claiming non-available items" do
      item = create(:item, status: :available)
      item.submit_claim!
      sign_in create(:user, :general)

      expect {
        post :create, params: {
          item_id: item.id,
          claim: { contact_info: "1", message: "x" }
        }
      }.not_to change(Claim, :count)

      expect(response).to redirect_to(item_path(item))
                      .or have_http_status(:unprocessable_content)
    end
  end

  describe "Staff changes status of claim" do
    it "sets claim to approved & item to claimed when staff approve" do
      staff = create(:user, :staff)
      item = build(:item, status: :claim_pending, facility: staff.facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: create(:user, :general), facility: item.facility,
      status: :pending)
      sign_in staff

      patch :update, params: { id: claim.id, claim: { status: "approved" } }
      expect(claim.reload).to be_approved
      expect(item.reload).to be_claimed
      expect(response).to redirect_to(claim_path(claim))
    end

    it "sets claim to rejected & item to available when staff reject" do
      staff = create(:user, :staff)
      item = build(:item, status: :claim_pending, facility: staff.facility)
      item.save!(validate: false)
      claim = create(:claim, item: item, user: create(:user, :general), facility: item.facility,
      status: :pending)
      sign_in staff

      patch :update, params: { id: claim.id, claim: { status: "rejected" } }
      expect(claim.reload).to be_rejected
      expect(item.reload).to be_available
      expect(response).to redirect_to(claim_path(claim))
    end
  end

  describe "Destroy claims" do
    it "returns the item to available when its pending claim is destroyed" do
      staff = create(:user, :staff)
      item = create(:item, status: :available, facility: staff.facility)
      item.submit_claim!
      claim = create(:claim, item: item, user: create(:user, :general),
                     facility: item.facility, status: :pending)
      sign_in staff

      expect {
        delete :destroy, params: { id: claim.id }
      }.to change(Claim, :count).by(-1)

      expect(item.reload).to be_available
      expect(response).to redirect_to(claims_path)
    end
  end
end