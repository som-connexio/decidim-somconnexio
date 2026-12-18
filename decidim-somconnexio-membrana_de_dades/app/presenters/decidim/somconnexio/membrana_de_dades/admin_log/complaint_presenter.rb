# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module AdminLog
        class ComplaintPresenter < Decidim::Log::BasePresenter
          private

          def action_string
            case action
            when "create"
              "decidim.somconnexio.membrana_de_dades.admin_log.complaint.#{action}"
            else
              super
            end
          end
        end
      end
    end
  end
end
