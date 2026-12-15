# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe Admin::ReportedCallsByCompany do
    subject { described_class.new(companies, question_id:).query }

    let(:organization) { create(:organization) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let(:question_id) { question.id }
    let(:company_option) { create(:response_option, question:) }
    let(:other_option) { create(:response_option, :free_text_enabled, question:) }
    let(:company) { create(:company, :published, organization:, response_option: company_option) }
    let(:companies) { [company] }

    def respond(option:, custom_body: nil, response_question: question)
      response = create(:response, questionnaire: response_question.questionnaire, question: response_question)
      create(:response_choice, response:, response_option: option, custom_body:, matrix_row: nil)
    end

    context "when the responses choose the company option" do
      before { 2.times { respond(option: company_option) } }

      it "counts them" do
        expect(subject).to eq(company.id => 2)
      end
    end

    context "when the free text responses match the company aliases" do
      before do
        create(:company_alias, company:, normalized_name: "verisure")
        create(:company_alias, company:, normalized_name: "bersiure")
        respond(option: other_option, custom_body: "  VeriSure ")
        respond(option: other_option, custom_body: "verisure")
        respond(option: other_option, custom_body: "Bersiure")
        respond(option: other_option, custom_body: "Securitas")
      end

      it "counts them after normalizing the text" do
        expect(subject).to eq(company.id => 3)
      end
    end

    context "when the company has responses by option and by alias" do
      before do
        create(:company_alias, company:, normalized_name: "verisure")
        respond(option: company_option)
        respond(option: other_option, custom_body: "verisure")
      end

      it "adds them up" do
        expect(subject).to eq(company.id => 2)
      end
    end

    context "when the response text belongs to an option without free text" do
      before do
        create(:company_alias, company:, normalized_name: "verisure")
        respond(option: create(:response_option, question:), custom_body: "verisure")
      end

      it "does not count it" do
        expect(subject).to eq({})
      end
    end

    context "when the responses belong to another question" do
      let(:other_question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }

      before do
        create(:company_alias, company:, normalized_name: "verisure")
        respond(option: create(:response_option, :free_text_enabled, question: other_question), custom_body: "verisure", response_question: other_question)
      end

      it "does not count them" do
        expect(subject).to eq({})
      end
    end

    context "when a company is not in the given companies" do
      let(:other_company) { create(:company, :pending, organization:) }

      before do
        create(:company_alias, company: other_company, normalized_name: "securitas")
        respond(option: other_option, custom_body: "securitas")
      end

      it "does not count it" do
        expect(subject).to eq({})
      end
    end

    context "when the company question is not configured" do
      let(:question_id) { nil }

      before { respond(option: company_option) }

      it "returns no counts" do
        expect(subject).to eq({})
      end
    end

    context "when there are no companies" do
      let(:companies) { [] }

      it "returns no counts" do
        expect(subject).to eq({})
      end
    end
  end
end
