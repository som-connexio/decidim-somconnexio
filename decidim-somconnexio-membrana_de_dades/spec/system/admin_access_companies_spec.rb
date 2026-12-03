# frozen_string_literal: true

require "rails_helper"

describe "AdminAccessCompanies" do
  let(:organization) { create(:organization) }

  before do
    switch_to_host(organization.host)
    login_as user, scope: :user
  end

  context "when the user is an admin" do
    let(:user) { create(:user, :admin, :confirmed, organization:) }

    it "shows the menu entry and the companies table" do
      visit decidim_admin.root_path

      click_on "Membrana de dades"

      expect(page).to have_css("h1", text: "Companies table")
      expect(page).to have_content("There are no companies yet.")
    end
  end

  context "when the user is not an admin" do
    let(:user) { create(:user, :confirmed, organization:) }

    it "does not allow access to the companies table" do
      visit decidim_admin_membrana_de_dades.companies_path

      expect(page).to have_content("You are not authorized to perform this action")
      expect(page).to have_current_path(decidim.root_path)
      expect(page).to have_no_css("h1", text: "Companies table")
    end
  end
end
