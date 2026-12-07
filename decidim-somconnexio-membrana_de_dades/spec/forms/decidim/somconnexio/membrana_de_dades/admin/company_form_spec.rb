# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades::Admin
  describe CompanyForm do
    subject(:form) { described_class.from_params(attributes).with_context(current_organization: organization, company:) }

    let(:organization) { create(:organization) }
    let(:company) { create(:company, :published, organization:) }
    let(:name) { { "en" => "Verisure", "ca" => "Verisure", "es" => "Verisure" } }
    let(:dpo_email) { "dpo@verisure.example.org" }
    let(:attributes) do
      {
        id: company.id,
        name:,
        dpo_email:,
        legal_name: "Verisure Securitas SL",
        category: "Seguretat"
      }
    end

    it { is_expected.to be_valid }

    context "when the name is missing" do
      let(:name) { { "en" => "", "ca" => "", "es" => "" } }

      it { is_expected.to be_invalid }
    end

    context "when the DPO email has an invalid format" do
      let(:dpo_email) { "not-an-email" }

      it { is_expected.to be_invalid }
    end

    context "when the DPO email is missing" do
      let(:dpo_email) { "" }

      context "and the company is published" do
        it { is_expected.to be_invalid }
      end

      context "and the company is pending" do
        let(:company) { create(:company, :pending, organization:, dpo_email: nil) }

        it { is_expected.to be_valid }
      end
    end

    context "when the name belongs to the company itself" do
      let(:company) { create(:company, :published, organization:, name:) }

      it { is_expected.to be_valid }
    end

    context "when another company of the organization has the same name" do
      before { create(:company, organization:, name: { "en" => "Other", "ca" => " VERISURE ", "es" => "Otra" }) }

      it "adds a taken error to every locale with that name" do
        expect(form).to be_invalid
        expect(form.errors.added?(:name_en, :taken)).to be(true)
        expect(form.errors.added?(:name_ca, :taken)).to be(true)
        expect(form.errors.added?(:name_es, :taken)).to be(true)
      end
    end

    context "when another company has the same name in its machine translations" do
      before { create(:company, organization:, name: { "en" => "Other", "machine_translations" => { "es" => "Verisure" } }) }

      it { is_expected.to be_invalid }
    end

    context "when a company of another organization has the same name" do
      before { create(:company, name:) }

      it { is_expected.to be_valid }
    end
  end
end
