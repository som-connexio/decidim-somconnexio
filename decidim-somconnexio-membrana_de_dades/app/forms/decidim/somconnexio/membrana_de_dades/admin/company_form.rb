# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompanyForm < Decidim::Form
          include Decidim::TranslatableAttributes

          translatable_attribute :name, String
          attribute :dpo_email, String
          attribute :legal_name, String
          attribute :category, String

          validates :name, translatable_presence: true
          validates :dpo_email, "valid_email_2/email": true, allow_blank: true
          validates :dpo_email, presence: true, if: :published_company?
          validate :name_uniqueness

          def published_company?
            context&.company&.published?
          end

          private

          def name_uniqueness
            return unless current_organization

            base_query = Company.where(organization: current_organization)
            base_query = base_query.where.not(id:) if persisted?

            company_names = []

            base_query.pluck(:name).each do |value|
              company_names += value.except("machine_translations").values
              company_names += value.fetch("machine_translations", {}).values
            end

            company_names = company_names.map { |company_name| Company.normalize_name(company_name) }.compact_blank

            name.each do |locale, value|
              next if value.is_a?(Hash)

              errors.add("name_#{locale}", :taken) if company_names.include?(Company.normalize_name(value))
            end
          end
        end
      end
    end
  end
end
