# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades::Admin
  describe ConsolidateCompanies do
    subject(:command) { described_class.new(form) }

    let(:organization) { create(:organization) }
    let(:user) { create(:user, :admin, :confirmed, organization:) }
    let(:participatory_process) { create(:participatory_process, organization:) }
    let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
    let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
    let!(:other_option) { create(:response_option, :free_text_enabled, question:) }

    let!(:pending_company) { create(:company, :pending, organization:, name: "verisure", dpo_email: nil) }
    let!(:other_pending_company) { create(:company, :pending, organization:, name: "bersiure", dpo_email: nil) }
    let!(:pending_alias) { create(:company_alias, company: pending_company, normalized_name: "verisure") }
    let!(:other_pending_alias) { create(:company_alias, company: other_pending_company, normalized_name: "bersiure") }

    let(:target_company_id) { nil }
    let(:name) { "Verisure" }
    let(:dpo_email) { "dpo@verisure.example.org" }

    let(:form) do
      CompaniesConsolidationForm.from_params(
        company_ids: [pending_company.id, other_pending_company.id],
        target_company_id:,
        name:,
        dpo_email:
      ).with_context(current_organization: organization, current_user: user)
    end

    let(:companies) { Decidim::Somconnexio::MembranaDeDades::Company.where(organization:) }

    before do
      allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(question.id)
    end

    context "when the form is not valid" do
      let(:dpo_email) { "" }

      it "broadcasts invalid" do
        expect { command.call }.to broadcast(:invalid)
      end

      it "does not change anything" do
        expect { command.call }.not_to change(companies, :count)
        expect(question.response_options.count).to eq(1)
      end
    end

    context "when consolidating into a new company" do
      let(:target) { companies.published.find_by(name:) }

      it "broadcasts ok with the new company" do
        expect { command.call }.to broadcast(:ok)
        expect(target).to be_present
      end

      it "creates a published company with the DPO email" do
        command.call

        expect(target).to be_published
        expect(target.dpo_email).to eq(dpo_email)
      end

      it "creates the response option of the company" do
        expect { command.call }.to change(question.response_options, :count).by(1)

        response_option = target.response_option
        expect(response_option.question).to eq(question)
        expect(response_option.body).to eq(organization.available_locales.index_with { name })
        expect(response_option.free_text).to be(false)
      end

      it "moves the aliases of the pending companies" do
        command.call

        expect(target.aliases.pluck(:normalized_name)).to contain_exactly("verisure", "bersiure")
        expect(pending_alias.reload.company).to eq(target)
        expect(other_pending_alias.reload.company).to eq(target)
      end

      it "destroys the pending companies" do
        command.call

        expect(companies.where(id: [pending_company.id, other_pending_company.id])).to be_empty
        expect(companies.pending).to be_empty
      end

      it "traces the creation and the consolidation", versioning: true do
        expect { command.call }.to change(Decidim::ActionLog, :count).by(2)

        expect(Decidim::ActionLog.where(resource: target).pluck(:action)).to contain_exactly("create", "consolidate")
      end

      context "when the name is not one of the aliases" do
        let(:name) { "Verisure Securitas" }

        it "adds an alias with the name of the new company" do
          command.call

          expect(target.aliases.pluck(:normalized_name)).to contain_exactly("verisure", "bersiure", "verisure securitas")
        end
      end
    end

    context "when consolidating into an existing company" do
      let!(:target) { create(:company, :published, organization:, name: "Verisure SA") }
      let!(:target_alias) { create(:company_alias, company: target, normalized_name: "verisure sa") }
      let(:target_company_id) { target.id }
      let(:name) { "" }
      let(:dpo_email) { "" }

      it "broadcasts ok with the target company" do
        expect { command.call }.to broadcast(:ok, target)
      end

      it "does not create another company" do
        expect { command.call }.to change(companies, :count).by(-2)
      end

      it "moves the aliases to the target company" do
        command.call

        expect(target.aliases.pluck(:normalized_name)).to contain_exactly("verisure", "bersiure", "verisure sa")
      end

      context "when the alias of the target name belongs to another company" do
        let!(:target_alias) { create(:company_alias, company: create(:company, :published, organization:), normalized_name: "verisure sa") }

        it "consolidates without adding the alias to the target company" do
          expect { command.call }.to broadcast(:ok, target)
          expect(target.aliases.pluck(:normalized_name)).to contain_exactly("verisure", "bersiure")
        end
      end

      it "creates the response option of the target company" do
        expect { command.call }.to change(question.response_options, :count).by(1)
        expect(target.reload).to be_included_in_question
      end

      context "when the target company is already included in the question" do
        let(:response_option) { create(:response_option, question:) }
        let!(:target) { create(:company, :published, organization:, name: "Verisure SA", response_option:) }

        it "does not create another response option" do
          expect { command.call }.not_to change(question.response_options, :count)
          expect(target.reload.response_option).to eq(response_option)
        end
      end
    end

    context "when there are responses of the users" do
      let(:response) { create(:response, questionnaire:, question:) }
      let!(:response_choice) { create(:response_choice, response:, response_option: other_option, custom_body: "verisure", matrix_row: nil) }

      it "does not change them" do
        expect { command.call }.not_to(change { response_choice.reload.attributes })
      end
    end

    context "when something fails during the consolidation" do
      before do
        allow(form).to receive(:company_question).and_return(question)
        allow(question.response_options).to receive(:create!).and_raise(ActiveRecord::RecordInvalid)
      end

      it "broadcasts invalid" do
        expect { command.call }.to broadcast(:invalid)
      end

      it "does not save anything" do
        expect { command.call }.not_to change(companies, :count)
        expect(pending_alias.reload.company).to eq(pending_company)
        expect(other_pending_alias.reload.company).to eq(other_pending_company)
      end
    end
  end
end
