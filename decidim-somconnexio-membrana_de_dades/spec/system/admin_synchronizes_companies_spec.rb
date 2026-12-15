# frozen_string_literal: true

require "rails_helper"

describe "AdminSynchronizesCompanies" do
  let(:organization) { create(:organization) }
  let(:user) { create(:user, :admin, :confirmed, organization:) }
  let(:company_question_id) { 123 }

  before do
    allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(company_question_id)
    switch_to_host(organization.host)
    login_as user, scope: :user
    visit decidim_admin_membrana_de_dades.companies_path
  end

  it "enqueues the synchronization job" do
    expect do
      click_on "Synchronize companies"
      expect(page).to have_content("The synchronization has started.")
    end.to have_enqueued_job(Decidim::Somconnexio::MembranaDeDades::SyncCompaniesJob).with(organization)

    expect(page).to have_current_path(decidim_admin_membrana_de_dades.companies_path)
  end

  context "when the company question is not configured" do
    let(:company_question_id) { nil }

    it "does not enqueue the job and warns the admin" do
      expect do
        click_on "Synchronize companies"
        expect(page).to have_content("The company question is not configured.")
      end.not_to have_enqueued_job(Decidim::Somconnexio::MembranaDeDades::SyncCompaniesJob)
    end
  end
end
