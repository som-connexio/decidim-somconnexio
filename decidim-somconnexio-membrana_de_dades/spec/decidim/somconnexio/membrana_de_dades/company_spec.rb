# frozen_string_literal: true

require "rails_helper"

describe Decidim::Somconnexio::MembranaDeDades::Company do
  subject { build(:company) }

  it { is_expected.to be_valid }

  context "when it is published without a DPO email" do
    subject { build(:company, :published, dpo_email: nil) }

    it { is_expected.to be_valid }
  end

  context "when the category belongs to the same organization" do
    subject { build(:company, organization:, category: create(:company_category, organization:)) }

    let(:organization) { create(:organization) }

    it { is_expected.to be_valid }
  end

  context "when the category belongs to another organization" do
    subject { build(:company, category: create(:company_category)) }

    it { is_expected.not_to be_valid }
  end

  context "when the linked response option is deleted" do
    let(:response_option) { create(:response_option) }
    let!(:company) { create(:company, :published, response_option:) }

    it "keeps the company and unlinks it from the question" do
      expect { response_option.destroy! }.not_to change(described_class, :count)
      expect(company.reload.decidim_forms_response_option_id).to be_nil
    end
  end

  describe "#add_name_alias!" do
    let(:company) { create(:company, name: " Veritas  Sec ") }

    it "adds an alias with the normalized name" do
      company.add_name_alias!

      expect(company.aliases.pluck(:normalized_name)).to eq(["veritas sec"])
      expect(company.aliases.first.organization).to eq(company.organization)
    end

    context "when the company already has the alias" do
      before { create(:company_alias, company:, normalized_name: "veritas sec") }

      it "does not add it again" do
        expect { company.add_name_alias! }.not_to change(company.aliases, :count)
      end
    end

    context "when the alias belongs to another company of the organization" do
      before { create(:company_alias, company: create(:company, organization: company.organization), normalized_name: "veritas sec") }

      it "raises an error" do
        expect { company.add_name_alias! }.to raise_error(ActiveRecord::RecordInvalid)
      end
    end
  end

  describe "check the log result" do
    it "overwrites the log presenter" do
      expect(described_class.log_presenter_class_for(:foo))
        .to eq Decidim::Somconnexio::MembranaDeDades::AdminLog::CompanyPresenter
    end
  end
end
