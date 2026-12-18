# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class ComplaintMailer < Decidim::ApplicationMailer
        def complaint_created(complaint)
          @complaint = complaint
          @organization = complaint.organization

          I18n.with_locale(@organization.default_locale) do
            mail(to: complaint.email_to, subject: complaint.email_subject)
          end
        end
      end
    end
  end
end
