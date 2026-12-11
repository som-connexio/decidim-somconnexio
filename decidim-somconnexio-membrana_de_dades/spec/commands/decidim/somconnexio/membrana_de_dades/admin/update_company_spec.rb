# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades::Admin
  describe UpdateCompany do
    subject { described_class.new(form, company) }

    let(:organization) { create(:organization) }
    let(:user) { create(:user, :admin, :confirmed, organization:) }
    let(:company) { create(:company, :published, organization:) }
    let(:name) { "Verisure" }
    let(:category) { " Seguretat " }

    let(:form) do
      double(
        invalid?: invalid,
        current_user: user,
        name:,
        dpo_email: "dpo@verisure.example.org",
        legal_name: "Verisure Securitas SL",
        category:
      )
    end
    let(:invalid) { false }

    context "when the form is not valid" do
      let(:invalid) { true }

      it "broadcasts invalid" do
        expect { subject.call }.to broadcast(:invalid)
      end

      it "does not update the company" do
        expect { subject.call }.not_to(change { company.reload.attributes })
      end
    end

    context "when the form is valid" do
      it "broadcasts ok" do
        expect { subject.call }.to broadcast(:ok, company)
      end

      it "updates the company" do
        subject.call
        company.reload

        expect(company.name).to eq(name)
        expect(company.dpo_email).to eq("dpo@verisure.example.org")
        expect(company.legal_name).to eq("Verisure Securitas SL")
        expect(company.category.name).to eq("Seguretat")
      end

      context "when the company is renamed" do
        let!(:previous_alias) { create(:company_alias, company:, normalized_name: "veritas") }

        it "adds an alias for the new name and keeps the previous ones" do
          subject.call

          expect(company.reload.aliases.pluck(:normalized_name)).to contain_exactly("veritas", "verisure")
        end
      end

      context "when the normalized name does not change" do
        let(:company) { create(:company, :published, organization:, name: "verisure") }

        before { create(:company_alias, company:, normalized_name: "verisure") }

        it "does not add any alias" do
          expect { subject.call }.not_to change(Decidim::Somconnexio::MembranaDeDades::CompanyAlias, :count)
        end
      end

      context "when the alias cannot be created" do
        before { create(:company_alias, company: create(:company, organization:), normalized_name: "verisure") }

        it "broadcasts invalid and does not update the company" do
          expect { subject.call }.to broadcast(:invalid)
          expect(company.reload.name).not_to eq(name)
        end
      end

      it "creates the category in the organization" do
        expect { subject.call }.to change(Decidim::Somconnexio::MembranaDeDades::CompanyCategory.where(organization:), :count).by(1)
      end

      context "when the category already exists with another case" do
        let!(:existing_category) { create(:company_category, organization:, name: "seguretat") }

        it "assigns the existing category" do
          expect { subject.call }.not_to change(Decidim::Somconnexio::MembranaDeDades::CompanyCategory, :count)
          expect(company.reload.category).to eq(existing_category)
        end
      end

      context "when the category exists in another organization" do
        let!(:other_category) { create(:company_category, name: "Seguretat") }

        it "creates a new category in the organization" do
          subject.call

          expect(company.reload.category).not_to eq(other_category)
          expect(company.category.organization).to eq(organization)
        end
      end

      context "when the category is blank" do
        let(:company) { create(:company, :published, organization:, category: create(:company_category, organization:)) }
        let(:category) { "" }

        it "removes the category from the company" do
          subject.call

          expect(company.reload.category).to be_nil
        end
      end

      it "traces the action", versioning: true do
        expect(Decidim.traceability)
          .to receive(:update!)
          .with(company, user, hash_including(:name, :dpo_email, :legal_name, category: kind_of(Decidim::Somconnexio::MembranaDeDades::CompanyCategory)))
          .and_call_original

        expect { subject.call }.to change(Decidim::ActionLog, :count)
        action_log = Decidim::ActionLog.last
        expect(action_log.version).to be_present
      end

      context "when the company has a response option" do
        let(:participatory_process) { create(:participatory_process, organization:) }
        let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
        let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
        let(:response_option) { create(:response_option, question:, body: { "en" => "Old name" }) }
        let(:company) { create(:company, :published, organization:, response_option:) }

        it "updates the body of the response option" do
          subject.call

          expect(response_option.reload.body).to eq(organization.available_locales.index_with { name })
        end

        context "when the response option cannot be updated" do
          before do
            allow(company).to receive(:response_option).and_return(response_option)
            allow(response_option).to receive(:update!).and_raise(ActiveRecord::RecordInvalid)
          end

          it "broadcasts invalid and does not update the company" do
            expect { subject.call }.to broadcast(:invalid)
            expect(company.reload.dpo_email).not_to eq("dpo@verisure.example.org")
          end
        end
      end
    end
  end
end
