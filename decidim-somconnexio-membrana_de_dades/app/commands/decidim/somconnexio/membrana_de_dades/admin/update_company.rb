# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class UpdateCompany < Decidim::Commands::UpdateResource
          fetch_form_attributes :name, :dpo_email, :legal_name, :category

          protected

          def run_after_hooks
            resource.response_option&.update!(body: resource.response_option_body)
          end
        end
      end
    end
  end
end
