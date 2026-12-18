# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class Complaint < ApplicationRecord
        include Decidim::Traceable

        self.table_name = "decidim_somconnexio_membrana_de_dades_complaints"

        belongs_to :organization,
                   class_name: "Decidim::Organization",
                   foreign_key: :decidim_organization_id

        belongs_to :company,
                   class_name: "Decidim::Somconnexio::MembranaDeDades::Company",
                   foreign_key: :decidim_somconnexio_membrana_de_dades_company_id,
                   inverse_of: :complaints

        has_many :calls,
                 class_name: "Decidim::Somconnexio::MembranaDeDades::ComplaintCall",
                 foreign_key: :decidim_somconnexio_membrana_de_dades_complaint_id,
                 inverse_of: :complaint,
                 dependent: :destroy

        validates :number, presence: true, uniqueness: { scope: :decidim_somconnexio_membrana_de_dades_company_id }
        validate :organization_matches_company
        validate :company_published

        scope :ordered, -> { order(:number) }

        def self.log_presenter_class_for(_log)
          Decidim::Somconnexio::MembranaDeDades::AdminLog::ComplaintPresenter
        end

        def title
          "Denúncia #{number} (#{company.name})"
        end

        private

        def organization_matches_company
          return if company.blank? || organization == company.organization

          errors.add(:organization, :invalid)
        end

        def company_published
          return if company.blank? || company.published?

          errors.add(:company, :invalid)
        end
      end
    end
  end
end
