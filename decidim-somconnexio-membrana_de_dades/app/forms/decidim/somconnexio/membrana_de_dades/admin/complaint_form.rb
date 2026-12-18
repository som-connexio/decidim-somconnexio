# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ComplaintForm < Decidim::Form
          mimic :complaint

          attribute :response_ids, [Integer]

          validates :response_ids, presence: true
          validate :calls_reported_and_not_denounced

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
        end
      end
    end
  end
end
