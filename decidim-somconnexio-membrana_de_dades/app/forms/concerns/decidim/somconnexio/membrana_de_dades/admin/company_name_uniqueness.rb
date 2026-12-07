# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        module CompanyNameUniqueness
          extend ActiveSupport::Concern

          private

          def name_uniqueness
            return unless current_organization

            company_names = Company.where(organization: current_organization)
                                   .where.not(id: name_uniqueness_excluded_ids)
                                   .pluck(:name)
                                   .flat_map { |value| value.except("machine_translations").values + value.fetch("machine_translations", {}).values }
                                   .map { |company_name| Company.normalize_name(company_name) }
                                   .compact_blank

            name.each do |locale, value|
              next if value.is_a?(Hash)

              errors.add("name_#{locale}", :taken) if company_names.include?(Company.normalize_name(value))
            end
          end

          def name_uniqueness_excluded_ids
            []
          end
        end
      end
    end
  end
end
