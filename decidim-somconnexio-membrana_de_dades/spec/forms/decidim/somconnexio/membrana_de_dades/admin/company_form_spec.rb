# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades::Admin
  describe CompanyForm do
    subject(:form) { described_class.from_params(attributes).with_context(current_organization: organization) }

    let(:organization) { create(:organization) }
    let(:company) { create(:company, :published, organization:) }
    let(:name) { "Verisure" }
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
      let(:name) { "" }

      it { is_expected.to be_invalid }
    end

    context "when the DPO email has an invalid format" do
      let(:dpo_email) { "not-an-email" }

      it { is_expected.to be_invalid }
    end

    context "when the DPO email is missing" do
      let(:dpo_email) { "" }

      it { is_expected.to be_invalid }
    end

    context "when the name belongs to the company itself" do
      let(:company) { create(:company, :published, organization:, name:) }

      it { is_expected.to be_valid }
    end

    context "when another company of the organization has the same name" do
      before { create(:company, organization:, name: " VERISURE ") }

      it "adds a taken error to the name" do
        expect(form).to be_invalid
        expect(form.errors.added?(:name, :taken)).to be(true)
      end
    end

    context "when a company of another organization has the same name" do
      before { create(:company, name:) }

      it { is_expected.to be_valid }
    end

    context "when the name matches an alias of another company of the organization" do
      before { create(:company_alias, company: create(:company, organization:), normalized_name: "verisure") }

      it "adds a taken error to the name" do
        expect(form).to be_invalid
        expect(form.errors.added?(:name, :taken)).to be(true)
      end
    end

    context "when the name matches an alias of the company itself" do
      before { create(:company_alias, company:, normalized_name: "verisure") }

      it { is_expected.to be_valid }
    end

    context "when the name matches an alias of a company of another organization" do
      before { create(:company_alias, normalized_name: "verisure") }

      it { is_expected.to be_valid }
    end

    describe ".from_model" do
      subject(:form) { described_class.from_model(company) }

      let(:company) { create(:company, organization:, category: create(:company_category, organization:, name: "Telecos")) }

      it "maps the category name" do
        expect(form.category).to eq("Telecos")
      end

      context "when the company has no category" do
        let(:company) { create(:company, organization:) }

        it "maps a blank category" do
          expect(form.category).to be_nil
        end
      end
    end
  end
end
