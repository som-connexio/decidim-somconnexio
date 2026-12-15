# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class RegisterDefaultCompanyCategories < Decidim::Command
        def initialize(organization)
          @organization = organization
        end

        def call
          categories = missing_names.map { |name| CompanyCategory.create!(organization:, name:) }

          broadcast(:ok, categories)
        end

        private

        attr_reader :organization

        def missing_names
          MembranaDeDades.default_company_categories - CompanyCategory.where(organization:).pluck(:name)
        end
      end
    end
  end
end
