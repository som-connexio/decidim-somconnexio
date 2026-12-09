# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class SyncCompaniesJob < Decidim::ApplicationJob
        queue_as :default

        def perform(organization)
          SyncCompanies.call(organization)
        end
      end
    end
  end
end
