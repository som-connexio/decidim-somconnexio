# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesSynchronizationsController < ApplicationController
          def create
            enforce_permission_to :sync, :company

            if MembranaDeDades.company_question_id.blank?
              flash[:alert] = I18n.t("companies_synchronizations.create.not_configured", scope: "decidim.somconnexio.membrana_de_dades.admin")
            else
              SyncCompaniesJob.perform_later(current_organization)
              flash[:notice] = I18n.t("companies_synchronizations.create.success", scope: "decidim.somconnexio.membrana_de_dades.admin")
            end

            redirect_to companies_path
          end
        end
      end
    end
  end
end
