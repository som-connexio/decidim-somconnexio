# frozen_string_literal: true

require "rails_helper"

describe "AdminConsolidatesCompanies", :js do
  let(:organization) { create(:organization) }
  let(:user) { create(:user, :admin, :confirmed, organization:) }
  let(:participatory_process) { create(:participatory_process, organization:) }
  let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
  let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
  let!(:other_option) { create(:response_option, :free_text_enabled, question:) }

  let!(:pending_company) { create(:company, :pending, organization:, name: "verisure", dpo_email: nil) }
  let!(:other_pending_company) { create(:company, :pending, organization:, name: "bersiure", dpo_email: nil) }

  def company_row(company)
    find("tr[data-company-id='#{company.id}']")
  end

  def select_pending_companies
    company_row(pending_company).find("input[type=checkbox]").check
    company_row(other_pending_company).find("input[type=checkbox]").check
  end

  def open_consolidation_drawer
    find_by_id("js-bulk-actions-button").click
    click_on "Consolidate the reported companies"
  end

  before do
    allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(question.id)
    switch_to_host(organization.host)
    login_as user, scope: :user
    visit decidim_admin_membrana_de_dades.companies_path
  end

  it "shows the number of selected companies" do
    select_pending_companies

    expect(page).to have_css("#js-selected-companies-count", text: "2")
  end

  context "when consolidating into a new company" do
    it "creates the company and includes it in the question" do
      select_pending_companies
      open_consolidation_drawer

      within "#consolidate-companies_drawer" do
        select "New company", from: "Target company"
        fill_in "Company name", with: "Verisure"
        fill_in "Data Protection Officer email of the affected company", with: "dpo@verisure.example.org"
        click_on "Consolidate"
      end

      expect(page).to have_content("Successfully consolidated the companies.")

      company = Decidim::Somconnexio::MembranaDeDades::Company.find_by(organization:, name: "Verisure")
      within company_row(company) do
        expect(page).to have_content("dpo@verisure.example.org")
        expect(page).to have_content("Yes")
      end
      expect(page).to have_no_css("tr[data-company-id='#{pending_company.id}']")
      expect(page).to have_no_css("tr[data-company-id='#{other_pending_company.id}']")
    end

    it "shows the errors when the DPO email is missing" do
      select_pending_companies
      open_consolidation_drawer

      within "#consolidate-companies_drawer" do
        fill_in "Company name", with: "Verisure"
        click_on "Consolidate"

        expect(page).to have_content("There was a problem consolidating the selected companies.")
      end

      expect(Decidim::Somconnexio::MembranaDeDades::Company.pending.count).to eq(2)
    end
  end

  context "when consolidating into an existing company" do
    let!(:target) { create(:company, :published, organization:, name: "Verisure SA") }

    it "consolidates the pending companies into it" do
      select_pending_companies
      open_consolidation_drawer

      within "#consolidate-companies_drawer" do
        select "Verisure SA", from: "Target company"

        expect(page).to have_no_field("Company name")

        click_on "Consolidate"
      end

      expect(page).to have_content("Successfully consolidated the companies.")
      within company_row(target) do
        expect(page).to have_content("Yes")
      end
      expect(page).to have_no_css("tr[data-company-id='#{pending_company.id}']")
    end
  end
end
