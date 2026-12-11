# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ReportedCallsByCompany < Decidim::Query
          def initialize(companies, question_id: MembranaDeDades.company_question_id)
            @companies = companies
            @question_id = question_id
          end

          def query
            return {} if question_id.blank? || companies.empty?

            calls_by_option.merge(calls_by_alias) { |_company_id, by_option, by_alias| by_option + by_alias }
          end

          private

          attr_reader :companies, :question_id

          def calls_by_option
            company_ids_by_option = companies.select(&:included_in_question?).to_h { |company| [company.decidim_forms_response_option_id, company.id] }
            return {} if company_ids_by_option.empty?

            question_choices.where(decidim_response_option_id: company_ids_by_option.keys)
                            .group(:decidim_response_option_id)
                            .count
                            .transform_keys(company_ids_by_option)
          end

          def calls_by_alias
            company_ids_by_alias = CompanyAlias.where(decidim_somconnexio_membrana_de_dades_company_id: companies.map(&:id))
                                               .pluck(:normalized_name, :decidim_somconnexio_membrana_de_dades_company_id)
                                               .to_h
            return {} if company_ids_by_alias.empty?

            normalized_custom_body = Company.normalized_name_sql("decidim_forms_response_choices.custom_body")

            question_choices.joins(:response_option)
                            .where(decidim_forms_response_options: { free_text: true })
                            .where("#{normalized_custom_body} IN (?)", company_ids_by_alias.keys)
                            .group(normalized_custom_body)
                            .count
                            .each_with_object(Hash.new(0)) { |(name, count), counts| counts[company_ids_by_alias[name]] += count }
          end

          def question_choices
            Decidim::Forms::ResponseChoice.joins(:response)
                                          .where(decidim_forms_responses: { decidim_question_id: question_id })
          end
        end
      end
    end
  end
end
