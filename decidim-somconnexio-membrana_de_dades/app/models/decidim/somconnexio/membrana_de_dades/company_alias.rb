# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class CompanyAlias < ApplicationRecord
        self.table_name = "decidim_somconnexio_membrana_de_dades_company_aliases"

        belongs_to :organization,
                   class_name: "Decidim::Organization",
                   foreign_key: :decidim_organization_id

        belongs_to :company,
                   class_name: "Decidim::Somconnexio::MembranaDeDades::Company",
                   foreign_key: :decidim_somconnexio_membrana_de_dades_company_id

        validates :normalized_name, presence: true, uniqueness: { scope: :decidim_organization_id }
        validate :organization_matches_company

        private

        def organization_matches_company
          return if company.blank? || organization == company.organization

          errors.add(:organization, :invalid)
        end
      end
    end
  end
end
