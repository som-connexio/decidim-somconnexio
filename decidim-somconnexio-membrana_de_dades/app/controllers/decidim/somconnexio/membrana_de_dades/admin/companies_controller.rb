# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesController < ApplicationController
          include Decidim::Paginable

          helper_method :companies, :reported_calls_count
          before_action { enforce_permission_to :read, :company }

          def index; end

          private

          def companies
            @companies ||= paginate(
              Company.where(organization: current_organization)
                     .order(Arel.sql("CASE status WHEN 'pending' THEN 0 ELSE 1 END"))
                     .ordered
            )
          end

          def reported_calls_count
            @reported_calls_count ||= ReportedCallsByCompany.new(companies).query
          end
        end
      end
    end
  end
end
