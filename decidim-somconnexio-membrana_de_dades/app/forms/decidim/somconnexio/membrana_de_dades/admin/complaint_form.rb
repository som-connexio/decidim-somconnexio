# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ComplaintForm < Decidim::Form
          mimic :complaint

          attribute :response_ids, [Integer]
          attribute :email_subject, String
          attribute :email_body, String

          validates :response_ids, :email_subject, :email_body, presence: true
          validate :calls_reported_and_not_denounced
          validate :company_has_dpo_email

          def company
            context.company
          end

          def calls
            @calls ||= CompanyReportedCalls.new(company).query
                                           .where(id: response_ids)
                                           .where.not(id: ComplaintCall.select(:decidim_forms_response_id))
          end

          private

          def calls_reported_and_not_denounced
            errors.add(:response_ids, :invalid) if calls.size != response_ids.uniq.size
          end

          def company_has_dpo_email
            return if company.dpo_email.present?

            errors.add(:base, I18n.t("decidim.somconnexio.membrana_de_dades.admin.complaints.form.dpo_email_missing"))
          end
        end
      end
    end
  end
end
