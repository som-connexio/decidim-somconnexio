# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class Engine < ::Rails::Engine
        isolate_namespace Decidim::Somconnexio::MembranaDeDades

        initializer "decidim_somconnexio.membrana_de_dades.register_pending_companies" do
          ActiveSupport::Notifications.subscribe("decidim.forms.response_questionnaire:after") do |_event_name, data|
            Decidim::Somconnexio::MembranaDeDades::RegisterPendingCompany.call(data[:resource], data.dig(:extra, :session_token))
          rescue StandardError => e
            Rails.logger.error("[MembranaDeDades] RegisterPendingCompany failed: #{e.class}: #{e.message}")
          end
        end
      end
    end
  end
end
