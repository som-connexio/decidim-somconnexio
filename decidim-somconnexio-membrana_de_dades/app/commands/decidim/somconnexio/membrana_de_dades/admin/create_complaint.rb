# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CreateComplaint < Decidim::Command
          def initialize(form)
            @form = form
          end

          def call
            return broadcast(:invalid) if form.invalid?

            transaction do
              company.lock!
              @complaint = create_complaint
              create_calls
            end

            ComplaintMailer.complaint_created(complaint).deliver_later

            broadcast(:ok, complaint)
          rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
            broadcast(:invalid)
          end

          private

          attr_reader :form, :complaint

          def company
            form.company
          end

          def create_complaint
            Decidim.traceability.create!(
              Complaint,
              form.current_user,
              organization: form.current_organization,
              company:,
              number: company.next_complaint_number,
              email_to: company.dpo_email,
              email_subject: form.email_subject,
              email_body: form.email_body
            )
          end

          def create_calls
            form.calls.each { |call| complaint.calls.create!(response: call) }
          end
        end
      end
    end
  end
end
