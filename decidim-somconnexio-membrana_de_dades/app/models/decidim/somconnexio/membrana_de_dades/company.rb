# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class Company < ApplicationRecord
        include Decidim::Traceable

        self.table_name = "decidim_somconnexio_membrana_de_dades_companies"

        enum :status, { pending: "pending", published: "published" }, default: :pending, validate: true

        belongs_to :organization,
                   class_name: "Decidim::Organization",
                   foreign_key: :decidim_organization_id

        belongs_to :response_option,
                   class_name: "Decidim::Forms::ResponseOption",
                   foreign_key: :decidim_forms_response_option_id,
                   optional: true

        belongs_to :category,
                   class_name: "Decidim::Somconnexio::MembranaDeDades::CompanyCategory",
                   foreign_key: :decidim_somconnexio_membrana_de_dades_company_category_id,
                   inverse_of: :companies,
                   optional: true

        has_many :aliases,
                 class_name: "Decidim::Somconnexio::MembranaDeDades::CompanyAlias",
                 foreign_key: :decidim_somconnexio_membrana_de_dades_company_id,
                 dependent: :destroy

        has_many :complaints,
                 class_name: "Decidim::Somconnexio::MembranaDeDades::Complaint",
                 foreign_key: :decidim_somconnexio_membrana_de_dades_company_id,
                 inverse_of: :company,
                 dependent: :restrict_with_error

        validates :name, presence: true
        validates :dpo_email, "valid_email_2/email": true, allow_blank: true
        validates :decidim_forms_response_option_id, uniqueness: true, allow_nil: true
        validate :category_organization_matches

        scope :ordered, -> { order(:created_at) }

        def self.normalize_name(name)
          name.to_s.squish.downcase
        end

        def self.normalized_name_sql(column)
          Arel.sql("LOWER(TRIM(REGEXP_REPLACE(#{column}, '\\s+', ' ', 'g')))")
        end

        def self.log_presenter_class_for(_log)
          Decidim::Somconnexio::MembranaDeDades::AdminLog::CompanyPresenter
        end

        def next_complaint_number
          complaints.maximum(:number).to_i + 1
        end

        def included_in_question?
          decidim_forms_response_option_id.present?
        end

        def response_option_body
          organization.available_locales.index_with { name }
        end

        def add_name_alias!
          normalized_name = self.class.normalize_name(name)
          return if aliases.exists?(normalized_name:)

          aliases.create!(organization:, normalized_name:)
        end

        private

        def category_organization_matches
          return if category.blank? || category.organization == organization

          errors.add(:category, :invalid)
        end
      end
    end
  end
end
