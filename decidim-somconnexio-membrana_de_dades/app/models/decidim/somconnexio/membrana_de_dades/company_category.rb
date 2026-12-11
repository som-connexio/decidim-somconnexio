# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class CompanyCategory < ApplicationRecord
        self.table_name = "decidim_somconnexio_membrana_de_dades_company_categories"

        belongs_to :organization,
                   class_name: "Decidim::Organization",
                   foreign_key: :decidim_organization_id

        has_many :companies,
                 class_name: "Decidim::Somconnexio::MembranaDeDades::Company",
                 foreign_key: :decidim_somconnexio_membrana_de_dades_company_category_id,
                 inverse_of: :category,
                 dependent: :nullify

        validates :name, presence: true, uniqueness: { scope: :decidim_organization_id }

        scope :ordered, -> { order(:name) }
      end
    end
  end
end
