# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module AdminLog
        class CompanyPresenter < Decidim::Log::BasePresenter
          private

          def action_string
            case action
            when "create", "delete", "update", "consolidate"
              "decidim.somconnexio.membrana_de_dades.admin_log.company.#{action}"
            else
              super
            end
          end

          def diff_fields_mapping
            {
              name: :string,
              dpo_email: :string,
              legal_name: :string,
              decidim_somconnexio_membrana_de_dades_company_category_id: "Decidim::Somconnexio::MembranaDeDades::AdminLog::ValueTypes::CategoryPresenter",
              status: :string
            }
          end

          def i18n_labels_scope
            "activemodel.attributes.somconnexio/membrana_de_dades/company"
          end
        end
      end
    end
  end
end
