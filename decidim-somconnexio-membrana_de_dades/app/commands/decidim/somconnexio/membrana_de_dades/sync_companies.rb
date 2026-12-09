# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class SyncCompanies < Decidim::Command
        def initialize(organization)
          @organization = organization
        end

        def call
          return broadcast(:invalid) if company_question.blank?

          broadcast(:ok, register_published_companies + register_pending_companies)
        end

        private

        attr_reader :organization

        def company_question
          @company_question ||= CompanyQuestion.for(organization)
        end

        def register_published_companies
          RegisterPublishedCompanies.call(company_question).fetch(:ok, [])
        end

        def register_pending_companies
          session_tokens.flat_map do |session_token|
            RegisterPendingCompany.call(company_question.questionnaire, session_token).fetch(:ok, [])
          end
        end

        def session_tokens
          company_question.responses
                          .joins(choices: :response_option)
                          .where(decidim_forms_response_options: { free_text: true })
                          .where.not(session_token: [nil, ""])
                          .distinct
                          .pluck(:session_token)
        end
      end
    end
  end
end
