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

    context "when there are companies" do
      let(:participatory_process) { create(:participatory_process, organization:) }
      let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
      let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
      let(:company_option) { create(:response_option, question:) }
      let(:other_option) { create(:response_option, :free_text_enabled, question:) }
      let!(:published_company) { create(:company, :published, organization:, name: "Verisure", response_option: company_option) }
      let!(:pending_company) { create(:company, :pending, organization:, name: "Bersiure", dpo_email: nil) }

      def respond(option:, custom_body: nil)
        response = create(:response, questionnaire:, question:)
        create(:response_choice, response:, response_option: option, custom_body:, matrix_row: nil)
      end

      before do
        allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(question.id)
        create(:company_alias, company: pending_company, normalized_name: "bersiure")
        2.times { respond(option: company_option) }
        respond(option: other_option, custom_body: "Bersiure")

        visit decidim_admin_membrana_de_dades.companies_path
      end

      it "shows each company with its data" do
        within "tr[data-company-id='#{published_company.id}']" do
          expect(page).to have_css("td[data-label='Company name']", text: "Verisure")
          expect(page).to have_css("td[data-label='Reported calls']", text: "2")
          expect(page).to have_css("td[data-label='Reported complaints']", text: "0")
          expect(page).to have_css("td[data-label='DPO email']", text: "dpo@example.com")
          expect(page).to have_css("td[data-label='Consolidated']", text: "Yes")
        end

        within "tr[data-company-id='#{pending_company.id}']" do
          expect(page).to have_css("td[data-label='Company name']", text: "Bersiure")
          expect(page).to have_css("td[data-label='Reported calls']", text: "1")
          expect(page).to have_css("td[data-label='DPO email']", text: "Pending")
          expect(page).to have_css("td[data-label='Consolidated']", text: "No")
        end
      end

      it "only allows editing the published companies" do
        within "tr[data-company-id='#{published_company.id}']" do
          expect(page).to have_link("Edit", href: decidim_admin_membrana_de_dades.edit_company_path(published_company), visible: :all)
        end

        within "tr[data-company-id='#{pending_company.id}']" do
          expect(page).to have_no_link("Edit", visible: :all)
        end
      end

      it "does not allow access to the edit page of a pending company" do
        visit decidim_admin_membrana_de_dades.edit_company_path(pending_company)

        expect(page).to have_content("You are not authorized to perform this action")
      end

      it "lists the pending companies first" do
        company_ids = page.all("tbody tr").map { |row| row["data-company-id"] }

        expect(company_ids).to eq([pending_company.id, published_company.id].map(&:to_s))
      end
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
