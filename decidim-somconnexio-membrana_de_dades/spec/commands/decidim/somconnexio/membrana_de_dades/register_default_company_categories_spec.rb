# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe RegisterDefaultCompanyCategories do
    subject { described_class.new(organization) }

    let(:organization) { create(:organization) }

    it "broadcasts ok with the created categories" do
      expect { subject.call }.to broadcast(:ok, [kind_of(CompanyCategory), kind_of(CompanyCategory)])
    end

    it "creates the default categories in the organization" do
      subject.call

      expect(CompanyCategory.where(organization:).pluck(:name)).to contain_exactly("Telecos", "Seguros")
    end

    context "when some category already exists" do
      before { create(:company_category, organization:, name: "Telecos") }

      it "only creates the missing ones" do
        expect { subject.call }.to change(CompanyCategory, :count).by(1)
        expect(CompanyCategory.where(organization:).pluck(:name)).to contain_exactly("Telecos", "Seguros")
      end
    end

    context "when it is called twice" do
      before { described_class.call(organization) }

      it "does not create categories" do
        expect { subject.call }.not_to change(CompanyCategory, :count)
      end
    end

    context "when another organization has the categories" do
      before { described_class.call(create(:organization)) }

      it "creates them in the organization" do
        expect { subject.call }.to change(CompanyCategory.where(organization:), :count).by(2)
      end
    end
  end
end
