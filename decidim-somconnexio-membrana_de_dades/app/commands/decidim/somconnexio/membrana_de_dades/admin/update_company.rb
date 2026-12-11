# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class UpdateCompany < Decidim::Commands::UpdateResource
          fetch_form_attributes :name, :dpo_email, :legal_name, :category

          protected

          def attributes = super.merge(category:)

          def run_after_hooks
            resource.response_option&.update!(body: resource.response_option_body)
            resource.add_name_alias!
          end

          private

          delegate :organization, to: :resource

          def category
            name = form.category.to_s.squish
            return if name.blank?

            categories = CompanyCategory.where(organization:)
            categories.find_by(CompanyCategory.arel_table[:name].lower.eq(name.downcase)) || categories.create!(name:)
          end
        end
      end
    end
  end
end
