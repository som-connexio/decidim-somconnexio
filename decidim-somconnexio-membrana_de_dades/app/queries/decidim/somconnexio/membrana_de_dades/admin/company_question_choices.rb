# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        module CompanyQuestionChoices
          private

          def question_choices
            Decidim::Forms::ResponseChoice.joins(:response)
                                          .where(decidim_forms_responses: { decidim_question_id: question_id })
          end

          def option_choices(option_ids)
            question_choices.where(decidim_response_option_id: option_ids)
          end

          def alias_choices(normalized_names)
            question_choices.joins(:response_option)
                            .where(decidim_forms_response_options: { free_text: true })
                            .where("#{normalized_custom_body} IN (?)", normalized_names)
          end

          def normalized_custom_body
            Company.normalized_name_sql("decidim_forms_response_choices.custom_body")
          end
        end
      end
    end
  end
end
