# frozen_string_literal: true

require "rails_helper"

describe Decidim::Somconnexio::MembranaDeDades::CompanyAlias do
  subject { build(:company_alias, company:, organization:) }

  let(:company) { create(:company) }
  let(:organization) { company.organization }

  it { is_expected.to be_valid }

  context "when the organization differs from the company organization" do
    let(:organization) { create(:organization) }

    it { is_expected.not_to be_valid }
  end

  context "when the normalized name is taken in the organization" do
    before { create(:company_alias, company: create(:company, organization:), normalized_name: subject.normalized_name) }

    it { is_expected.not_to be_valid }
  end

  context "when the normalized name is taken in another organization" do
    before { create(:company_alias, normalized_name: subject.normalized_name) }

    it { is_expected.to be_valid }
  end
end
