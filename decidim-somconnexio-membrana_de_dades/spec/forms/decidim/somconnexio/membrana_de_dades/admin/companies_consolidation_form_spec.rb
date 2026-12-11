# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades::Admin
  describe CompaniesConsolidationForm do
    subject(:form) { described_class.from_params(attributes).with_context(current_organization: organization, current_user: user) }

    let(:organization) { create(:organization) }
    let(:user) { create(:user, :admin, :confirmed, organization:) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let(:company_question_id) { question.id }

    let!(:pending_company) { create(:company, :pending, organization:, name: "verisure", dpo_email: nil) }
    let!(:other_pending_company) { create(:company, :pending, organization:, name: "bersiure", dpo_email: nil) }
    let(:company_ids) { [pending_company.id, other_pending_company.id] }
    let(:target_company_id) { nil }
    let(:name) { "Verisure" }
    let(:dpo_email) { "dpo@verisure.example.org" }

    let(:attributes) do
      {
        company_ids:,
        target_company_id:,
        name:,
        dpo_email:
      }
    end

    before do
      allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(company_question_id)
    end

    context "when consolidating into a new company" do
      it { is_expected.to be_valid }

      it "is a new company" do
        expect(form.new_company?).to be(true)
        expect(form.target_company).to be_nil
      end

      context "when the name is missing" do
        let(:name) { "" }

        it { is_expected.to be_invalid }
      end

      context "when the DPO email is missing" do
        let(:dpo_email) { "" }

        it "adds an error to the DPO email" do
          expect(form).to be_invalid
          expect(form.errors).to include(:dpo_email)
        end
      end

      context "when the DPO email has an invalid format" do
        let(:dpo_email) { "not-an-email" }

        it { is_expected.to be_invalid }
      end

      context "when the name matches one of the selected companies" do
        let(:name) { " VERISURE " }

        it { is_expected.to be_valid }
      end

      context "when another company of the organization has the same name" do
        before { create(:company, :published, organization:, name: "Verisure") }

        it "adds a taken error to the name" do
          expect(form).to be_invalid
          expect(form.errors.added?(:name, :taken)).to be(true)
        end
      end

      context "when a company of another organization has the same name" do
        before { create(:company, :published, name: "Verisure") }

        it { is_expected.to be_valid }
      end

      context "when the name matches an alias of another company of the organization" do
        before { create(:company_alias, company: create(:company, :published, organization:), normalized_name: "verisure") }

        it "adds a taken error to the name" do
          expect(form).to be_invalid
          expect(form.errors.added?(:name, :taken)).to be(true)
        end
      end

      context "when the name matches an alias of one of the selected companies" do
        before { create(:company_alias, company: other_pending_company, normalized_name: "verisure") }

        it { is_expected.to be_valid }
      end
    end

    context "when consolidating into an existing company" do
      let(:target_company) { create(:company, :published, organization:) }
      let(:target_company_id) { target_company.id }
      let(:name) { "" }
      let(:dpo_email) { "" }

      it { is_expected.to be_valid }

      it "returns the target company" do
        expect(form.new_company?).to be(false)
        expect(form.target_company).to eq(target_company)
      end

      context "when the target company is not published" do
        let(:target_company) { create(:company, :pending, organization:) }

        it "adds an error to the target company" do
          expect(form).to be_invalid
          expect(form.errors).to include(:target_company)
        end
      end

      context "when the target company belongs to another organization" do
        let(:target_company) { create(:company, :published) }

        it { is_expected.to be_invalid }
      end
    end

    context "when there are no selected companies" do
      let(:company_ids) { [] }

      it "adds an error to the companies" do
        expect(form).to be_invalid
        expect(form.errors).to include(:companies)
      end
    end

    context "when one of the selected companies is not pending" do
      let(:published_company) { create(:company, :published, organization:) }
      let(:company_ids) { [pending_company.id, published_company.id] }

      it "adds an invalid error to the company ids" do
        expect(form).to be_invalid
        expect(form.errors.added?(:company_ids, :invalid)).to be(true)
      end
    end

    context "when one of the selected companies belongs to another organization" do
      let(:foreign_company) { create(:company, :pending) }
      let(:company_ids) { [pending_company.id, foreign_company.id] }

      it "adds an invalid error to the company ids" do
        expect(form).to be_invalid
        expect(form.errors.added?(:company_ids, :invalid)).to be(true)
      end
    end

    context "when the company question is not configured" do
      let(:company_question_id) { nil }

      it "adds an error to the company question" do
        expect(form).to be_invalid
        expect(form.errors).to include(:company_question)
      end
    end

    context "when the company question belongs to another organization" do
      let(:other_participatory_process) { create(:participatory_process) }
      let(:other_questionnaire) { create(:questionnaire, questionnaire_for: other_participatory_process) }
      let(:other_question) { create(:questionnaire_question, questionnaire: other_questionnaire, question_type: :single_option) }
      let(:company_question_id) { other_question.id }

      it "adds an error to the company question" do
        expect(form).to be_invalid
        expect(form.errors).to include(:company_question)
      end
    end
  end
end
