# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesController < ApplicationController
          include Decidim::Paginable

          helper_method :companies, :company, :reported_calls_count, :denounced_calls_count, :company_category_options
          before_action(only: :index) { enforce_permission_to :read, :company }

          def index; end

          def edit
            enforce_permission_to(:update, :company, company:)
            @form = form(CompanyForm).from_model(company)
          end

          def update
            enforce_permission_to(:update, :company, company:)
            @form = form(CompanyForm).from_params(params)

            UpdateCompany.call(@form, company) do
              on(:ok) do
                flash[:notice] = I18n.t("companies.update.success", scope: "decidim.somconnexio.membrana_de_dades.admin")
                redirect_to companies_path
              end

              on(:invalid) do
                flash.now[:alert] = I18n.t("companies.update.invalid", scope: "decidim.somconnexio.membrana_de_dades.admin")
                render :edit, status: :unprocessable_content
              end
            end
          end

          private

          def organization_companies
            Company.where(organization: current_organization)
          end

          def companies
            @companies ||= paginate(
              organization_companies
                .order(Arel.sql("CASE status WHEN 'pending' THEN 0 ELSE 1 END"))
                .ordered
            )
          end

          def company
            @company ||= organization_companies.find(params[:id])
          end

          def company_category_options(selected_name)
            names = CompanyCategory.where(organization: current_organization).ordered.pluck(:name)
            names |= [selected_name] if selected_name.present?
            names
          end

          def reported_calls_count
            @reported_calls_count ||= ReportedCallsByCompany.new(companies).query
          end

          def denounced_calls_count
            @denounced_calls_count ||= DenouncedCallsByCompany.new(companies).query
          end
        end
      end
    end
  end
end
