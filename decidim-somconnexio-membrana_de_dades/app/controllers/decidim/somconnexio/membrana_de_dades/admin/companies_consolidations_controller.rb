# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesConsolidationsController < ApplicationController
          layout false
          helper_method :published_companies

          def new
            enforce_permission_to :consolidate, :company
            @form = form(Admin::CompaniesConsolidationForm).from_params(params)
          end

          def create
            enforce_permission_to :consolidate, :company

            @form = form(Admin::CompaniesConsolidationForm).from_params(params)

            Admin::ConsolidateCompanies.call(@form) do
              on(:ok) do
                flash[:notice] = I18n.t("companies_consolidations.create.success", scope: "decidim.somconnexio.membrana_de_dades.admin") # rubocop:disable Rails/ActionControllerFlashBeforeRender
                render json: { redirect_url: companies_path }
              end

              on(:invalid) do
                flash.now[:alert_html] = Decidim::ValidationErrorsPresenter.new(
                  I18n.t("companies_consolidations.create.invalid", scope: "decidim.somconnexio.membrana_de_dades.admin"),
                  @form
                ).message
                render :new, status: :unprocessable_content
              end
            end
          end

          private

          def published_companies
            @published_companies ||= Company.where(organization: current_organization).published.order(:name)
          end
        end
      end
    end
  end
end
