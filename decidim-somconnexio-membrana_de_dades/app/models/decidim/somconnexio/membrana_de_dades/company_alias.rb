# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class CompanyAlias < ApplicationRecord
        self.table_name = "decidim_somconnexio_membrana_de_dades_company_aliases"

        belongs_to :company,
                   class_name: "Decidim::Somconnexio::MembranaDeDades::Company",
                   foreign_key: :decidim_somconnexio_membrana_de_dades_company_id

        validates :normalized_name, presence: true
      end
    end
  end
end
