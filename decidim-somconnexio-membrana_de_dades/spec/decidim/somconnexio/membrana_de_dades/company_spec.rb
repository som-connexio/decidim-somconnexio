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

  describe "check the log result" do
    it "overwrites the log presenter" do
      expect(described_class.log_presenter_class_for(:foo))
        .to eq Decidim::Somconnexio::MembranaDeDades::AdminLog::CompanyPresenter
    end
  end
end
