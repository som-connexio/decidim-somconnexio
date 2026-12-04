# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class Company < ApplicationRecord
        include Decidim::TranslatableAttributes
        include Decidim::TranslatableResource
        include Decidim::Traceable

        self.table_name = "decidim_somconnexio_membrana_de_dades_companies"

        translatable_fields :name

        enum :status, { pending: "pending", published: "published" }, default: :pending, validate: true

        belongs_to :organization,
                   class_name: "Decidim::Organization",
                   foreign_key: :decidim_organization_id

        belongs_to :response_option,
                   class_name: "Decidim::Forms::ResponseOption",
                   foreign_key: :decidim_forms_response_option_id,
                   optional: true

        has_many :aliases,
                 class_name: "Decidim::Somconnexio::MembranaDeDades::CompanyAlias",
                 foreign_key: :decidim_somconnexio_membrana_de_dades_company_id,
                 dependent: :destroy

        validates :name, presence: true
        validates :dpo_email, presence: true, if: :published?
        validates :dpo_email, "valid_email_2/email": true, allow_blank: true
        validates :decidim_forms_response_option_id, uniqueness: true, allow_nil: true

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

        def included_in_question?
          decidim_forms_response_option_id.present?
        end
      end
    end
  end
end
