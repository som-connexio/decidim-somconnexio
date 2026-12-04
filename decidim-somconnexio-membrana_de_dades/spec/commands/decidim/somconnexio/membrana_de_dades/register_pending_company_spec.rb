# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe RegisterPendingCompany do
    subject { described_class.new(questionnaire, session_token) }

    let(:organization) { create(:organization) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let!(:company_option) { create(:response_option, question:) }
    let!(:other_option) { create(:response_option, :free_text_enabled, question:) }
    let(:session_token) { "session-token" }
    let(:company_question_id) { question.id }

    before do
      allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(company_question_id)
    end

    def respond(custom_body: nil, option: other_option, token: session_token, response_question: question)
      response = create(:response, questionnaire: response_question.questionnaire, question: response_question, session_token: token)
      create(:response_choice, response:, response_option: option, custom_body:, matrix_row: nil)
    end

    context "when the response has a free text company" do
      before { respond(custom_body: "  Verisure  ") }

      it "broadcasts ok with the created companies" do
        expect { subject.call }.to broadcast(:ok, [kind_of(Company)])
      end

      it "creates a pending company with its alias" do
        expect { subject.call }.to change(Company, :count).by(1)

        company = Company.last
        expect(company).to be_pending
        expect(company.organization).to eq(organization)
        expect(company.name[organization.default_locale]).to eq("Verisure")
        expect(company.aliases.pluck(:normalized_name)).to eq(["verisure"])
        expect(company.aliases.first.organization).to eq(organization)
      end

      context "when the alias already exists in the organization" do
        before { create(:company_alias, company: create(:company, organization:), normalized_name: "verisure") }

        it "does not create a company" do
          expect { subject.call }.not_to change(Company, :count)
        end
      end

      context "when the alias exists in another organization" do
        before { create(:company_alias, normalized_name: "verisure") }

        it "creates a company" do
          expect { subject.call }.to change(Company, :count).by(1)
        end
      end

      context "when the alias is created concurrently" do
        before do
          create(:company_alias, company: create(:company, organization:), normalized_name: "verisure")
          allow(CompanyAlias).to receive(:exists?).and_return(false)
        end

        it "does not create a company" do
          expect { subject.call }.not_to change(Company, :count)
        end

        it "broadcasts ok without companies" do
          expect { subject.call }.to broadcast(:ok, [])
        end
      end

      context "when the company is invalid" do
        before do
          allow(Company).to receive(:create!).and_raise(ActiveRecord::RecordInvalid.new(Company.new))
          allow(Rails.logger).to receive(:error)
        end

        it "broadcasts ok without companies" do
          expect { subject.call }.to broadcast(:ok, [])
        end

        it "logs the error" do
          subject.call

          expect(Rails.logger).to have_received(:error).with(/Pending company "Verisure" not registered/)
        end
      end
    end

    context "when the response chooses a regular option" do
      before { respond(option: company_option) }

      it "does not create a company" do
        expect { subject.call }.not_to change(Company, :count)
      end
    end

    context "when the free text is blank" do
      before { respond(custom_body: "   ") }

      it "does not create a company" do
        expect { subject.call }.not_to change(Company, :count)
      end
    end

    context "when the free text belongs to another session" do
      before { respond(custom_body: "Verisure", token: "another-token") }

      it "does not create a company" do
        expect { subject.call }.not_to change(Company, :count)
      end
    end

    context "when the questionnaire does not include the company question" do
      let(:company_question_id) { create(:questionnaire_question).id }

      before { respond(custom_body: "Verisure") }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end

      it "does not create a company" do
        expect { subject.call }.not_to change(Company, :count)
      end
    end

    context "when the company question is not configured" do
      let(:company_question_id) { nil }

      before { respond(custom_body: "Verisure") }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end
    end

    context "when there is no session token" do
      let(:session_token) { nil }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end
    end
  end
end
