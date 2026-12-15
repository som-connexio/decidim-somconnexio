# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe SyncCompanies do
    subject { described_class.new(organization) }

    let(:organization) { create(:organization) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let!(:company_option) { create(:response_option, question:, body: { "en" => "Verisure" }) }
    let!(:other_option) { create(:response_option, :free_text_enabled, question:, body: { "en" => "Other" }) }
    let(:company_question_id) { question.id }

    before do
      allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(company_question_id)
    end

    def respond(custom_body:, token:)
      response = create(:response, questionnaire:, question:, session_token: token)
      create(:response_choice, response:, response_option: other_option, custom_body:, matrix_row: nil)
    end

    context "when there are response options and free text responses" do
      before do
        respond(custom_body: "Bersiure", token: "token-1")
        respond(custom_body: " bersiure ", token: "token-2")
        respond(custom_body: "Endesa", token: "token-3")
      end

      it "broadcasts ok with the created companies" do
        expect { subject.call }.to broadcast(:ok, contain_exactly(kind_of(Company), kind_of(Company), kind_of(Company)))
      end

      it "registers the published and the pending companies" do
        subject.call

        expect(Company.published.pluck(:name)).to contain_exactly("Verisure")
        expect(Company.pending.pluck(:name)).to contain_exactly("Bersiure", "Endesa")
      end

      it "does not duplicate companies when it runs again" do
        subject.call

        expect { subject.call }.not_to change(Company, :count)
      end
    end

    context "when the company question is not configured" do
      let(:company_question_id) { nil }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end
    end

    context "when the company question does not exist" do
      let(:company_question_id) { 0 }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end
    end

    context "when the company question belongs to another organization" do
      subject { described_class.new(create(:organization)) }

      it "broadcasts invalid and does not create companies" do
        expect { subject.call }.to broadcast(:invalid)
        expect(Company.count).to eq(0)
      end
    end
  end
end
