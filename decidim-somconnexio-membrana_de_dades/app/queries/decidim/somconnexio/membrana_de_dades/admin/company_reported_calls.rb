# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompanyReportedCalls < Decidim::Query
          include CompanyQuestionChoices

          def initialize(company, question_id: MembranaDeDades.company_question_id)
            @company = company
            @question_id = question_id
          end

          def query
            return Decidim::Forms::Response.none if question_id.blank?

            responses_with(option_choices(Array(company.decidim_forms_response_option_id)))
              .or(responses_with(alias_choices(company.aliases.pluck(:normalized_name))))
          end

          private

          attr_reader :company, :question_id

          def responses_with(choices)
            Decidim::Forms::Response.where(id: choices.select(:decidim_response_id))
          end
        end
      end
    end
  end
end
