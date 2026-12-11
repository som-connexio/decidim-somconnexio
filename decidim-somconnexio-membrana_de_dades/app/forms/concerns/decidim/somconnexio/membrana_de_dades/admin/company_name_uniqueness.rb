# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        module CompanyNameUniqueness
          extend ActiveSupport::Concern

          private

          def name_uniqueness
            return if current_organization.blank? || name.blank?

            errors.add(:name, :taken) if name_taken_by_company? || name_taken_by_alias?
          end

          def name_taken_by_company?
            Company.where(organization: current_organization)
                   .where.not(id: name_uniqueness_excluded_ids)
                   .exists?(["#{Company.normalized_name_sql("name")} = ?", Company.normalize_name(name)])
          end

          def name_taken_by_alias?
            CompanyAlias.where(organization: current_organization, normalized_name: Company.normalize_name(name))
                        .where.not(decidim_somconnexio_membrana_de_dades_company_id: name_uniqueness_excluded_ids)
                        .exists?
          end

          def name_uniqueness_excluded_ids
            []
          end
        end
      end
    end
  end
end
