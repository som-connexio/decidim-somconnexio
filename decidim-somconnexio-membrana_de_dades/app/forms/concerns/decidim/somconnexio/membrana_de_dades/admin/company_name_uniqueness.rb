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

            taken = Company.where(organization: current_organization)
                           .where.not(id: name_uniqueness_excluded_ids)
                           .exists?(["#{Company.normalized_name_sql("name")} = ?", Company.normalize_name(name)])

            errors.add(:name, :taken) if taken
          end

          def name_uniqueness_excluded_ids
            []
          end
        end
      end
    end
  end
end
