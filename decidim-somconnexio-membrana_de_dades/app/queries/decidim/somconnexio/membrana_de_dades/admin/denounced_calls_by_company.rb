# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class DenouncedCallsByCompany < Decidim::Query
          def initialize(companies)
            @companies = companies
          end

          def query
            return {} if companies.empty?

            Complaint.where(company: companies)
                     .joins(:calls)
                     .group(:decidim_somconnexio_membrana_de_dades_company_id)
                     .count
          end

          private

          attr_reader :companies
        end
      end
    end
  end
end
