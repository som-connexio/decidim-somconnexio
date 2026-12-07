# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesConsolidationForm < Decidim::Form
          include Decidim::TranslatableAttributes
          include CompanyNameUniqueness

          mimic :companies_consolidation

          attribute :company_ids, [Integer]
          attribute :target_company_id, Integer
          translatable_attribute :name, String
          attribute :dpo_email, String

          validates :companies, :company_question, presence: true
          validates :target_company, presence: true, unless: :new_company?
          validates :name, translatable_presence: true, if: :new_company?
          validates :dpo_email, presence: true, "valid_email_2/email": true, if: :new_company?
          validate :all_companies_pending
          validate :name_uniqueness, if: :new_company?

          def new_company?
            target_company_id.blank?
          end

          def companies
            @companies ||= organization_companies.pending.where(id: company_ids)
          end

          def target_company
            return if new_company?

            @target_company ||= organization_companies.published.find_by(id: target_company_id)
          end

          def company_question
            return if MembranaDeDades.company_question_id.blank?

            @company_question ||= Decidim::Forms::Question.find_by(id: MembranaDeDades.company_question_id)
          end

          private

          def organization_companies
            Company.where(organization: current_organization)
          end

          def all_companies_pending
            errors.add(:company_ids, :invalid) if companies.size != company_ids.uniq.size
          end

          def name_uniqueness_excluded_ids
            company_ids
          end
        end
      end
    end
  end
end
