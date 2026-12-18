# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ReportedCallsByCompany < Decidim::Query
          include CompanyQuestionChoices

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

            option_choices(company_ids_by_option.keys).group(:decidim_response_option_id)
                                                      .count
                                                      .transform_keys(company_ids_by_option)
          end

          def calls_by_alias
            company_ids_by_alias = CompanyAlias.where(decidim_somconnexio_membrana_de_dades_company_id: companies.map(&:id))
                                               .pluck(:normalized_name, :decidim_somconnexio_membrana_de_dades_company_id)
                                               .to_h
            return {} if company_ids_by_alias.empty?

            alias_choices(company_ids_by_alias.keys).group(normalized_custom_body)
                                                    .count
                                                    .each_with_object(Hash.new(0)) { |(name, count), counts| counts[company_ids_by_alias[name]] += count }
          end
        end
      end
    end
  end
end
