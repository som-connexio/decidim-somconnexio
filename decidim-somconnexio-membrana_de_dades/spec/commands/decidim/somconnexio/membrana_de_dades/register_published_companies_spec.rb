# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe RegisterPublishedCompanies do
    subject { described_class.new(question) }

    let(:organization) { create(:organization) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let!(:company_option) { create(:response_option, question:, body: { "en" => "Verisure", "ca" => " VeriSure ", "es" => "Verisure España" }) }
    let!(:other_option) { create(:response_option, :free_text_enabled, question:, body: { "en" => "Other" }) }

    it "broadcasts ok with the created companies" do
      expect { subject.call }.to broadcast(:ok, [kind_of(Company)])
    end

    it "creates a published company linked to the response option" do
      expect { subject.call }.to change(Company, :count).by(1)

      company = Company.last
      expect(company).to be_published
      expect(company.organization).to eq(organization)
      expect(company.response_option).to eq(company_option)
      expect(company.name).to eq(company_option.body)
      expect(company.dpo_email).to be_nil
    end

    it "creates an alias for each distinct translation of the option" do
      subject.call

      company = Company.last
      expect(company.aliases.pluck(:normalized_name)).to contain_exactly("verisure", "verisure españa")
      expect(company.aliases.map(&:organization).uniq).to eq([organization])
    end

    it "does not create a company for the free text option" do
      subject.call

      expect(Company.where(response_option: other_option)).not_to exist
    end

    context "when the option already has a company" do
      before { create(:company, :published, organization:, response_option: company_option) }

      it "does not create a company" do
        expect { subject.call }.not_to change(Company, :count)
      end

      it "broadcasts ok without companies" do
        expect { subject.call }.to broadcast(:ok, [])
      end
    end

    context "when an alias already belongs to another company" do
      before { create(:company_alias, company: create(:company, :pending, organization:), normalized_name: "verisure") }

      it "creates the company with the available aliases" do
        expect { subject.call }.to change(Company, :count).by(1)

        expect(Company.find_by(response_option: company_option).aliases.pluck(:normalized_name)).to eq(["verisure españa"])
      end
    end

    context "when the alias exists in another organization" do
      before { create(:company_alias, normalized_name: "verisure") }

      it "creates the company with all its aliases" do
        subject.call

        expect(Company.find_by(response_option: company_option).aliases.pluck(:normalized_name)).to contain_exactly("verisure", "verisure españa")
      end
    end

    context "when the company is invalid" do
      let!(:second_option) { create(:response_option, question:, body: { "en" => "Securitas" }) }

      before do
        allow(Company).to receive(:create!).and_call_original
        allow(Company).to receive(:create!).with(hash_including(response_option: company_option))
                                           .and_raise(ActiveRecord::RecordInvalid.new(Company.new))
        allow(Rails.logger).to receive(:error)
      end

      it "registers the other options" do
        expect { subject.call }.to broadcast(:ok, [having_attributes(response_option: second_option)])
      end

      it "logs the error" do
        subject.call

        expect(Rails.logger).to have_received(:error).with(/Published company for response option #{company_option.id} not registered/)
      end
    end

    context "when the question is missing" do
      let(:question) { nil }
      let!(:company_option) { nil }
      let!(:other_option) { nil }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end
    end
  end
end
