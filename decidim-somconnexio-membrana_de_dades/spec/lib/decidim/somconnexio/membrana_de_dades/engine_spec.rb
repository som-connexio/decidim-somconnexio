# frozen_string_literal: true

require "rails_helper"

module Decidim::Somconnexio::MembranaDeDades
  describe Engine do
    describe "decidim.forms.response_questionnaire:after subscriber" do
      let(:organization) { create(:organization) }
      let(:participatory_process) { create(:participatory_process, organization:) }
      let(:questionnaire) { create(:questionnaire, questionnaire_for: participatory_process) }
      let(:question) { create(:questionnaire_question, questionnaire:, question_type: :single_option) }
      let(:other_option) { create(:response_option, :free_text_enabled, question:) }
      let(:session_token) { "session-token" }

      def publish_event
        ActiveSupport::Notifications.publish(
          "decidim.forms.response_questionnaire:after",
          resource: questionnaire,
          extra: { session_token:, questionnaire: }
        )
      end

      before do
        allow(Decidim::Somconnexio::MembranaDeDades).to receive(:company_question_id).and_return(question.id)
        response = create(:response, questionnaire:, question:, session_token:)
        create(:response_choice, response:, response_option: other_option, custom_body: "Verisure", matrix_row: nil)
      end

      it "registers the pending companies of the response" do
        expect { publish_event }.to change(Company, :count).by(1)
      end

      it "calls the command with the questionnaire and the session token" do
        allow(RegisterPendingCompany).to receive(:call)

        publish_event

        expect(RegisterPendingCompany).to have_received(:call).with(questionnaire, session_token)
      end

      context "when the command fails" do
        before do
          allow(RegisterPendingCompany).to receive(:call).and_raise(StandardError, "boom")
          allow(Rails.logger).to receive(:error)
        end

        it "does not raise" do
          expect { publish_event }.not_to raise_error
        end

        it "logs the error" do
          publish_event

          expect(Rails.logger).to have_received(:error).with(/RegisterPendingCompany failed: StandardError: boom/)
        end
      end
    end
  end
end
