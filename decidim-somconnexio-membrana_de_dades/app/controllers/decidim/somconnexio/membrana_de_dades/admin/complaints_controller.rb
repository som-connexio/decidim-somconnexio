# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ComplaintsController < ApplicationController
          include Decidim::Paginable

          helper_method :company, :calls, :complaint_by_call, :complaint

          def index
            enforce_permission_to :read, :complaint, company:
          end

          def show
            enforce_permission_to :read, :complaint, company:
          end

          def create
            enforce_permission_to :create, :complaint, company:
            @form = form(ComplaintForm).from_params(params, company:)

            CreateComplaint.call(@form) do
              on(:ok) do |complaint|
                flash[:notice] = I18n.t("complaints.create.success", scope: "decidim.somconnexio.membrana_de_dades.admin", number: complaint.number)
                redirect_to company_complaints_path(company)
              end

              on(:invalid) do
                flash[:alert] = I18n.t("complaints.create.invalid", scope: "decidim.somconnexio.membrana_de_dades.admin")
                redirect_to company_complaints_path(company)
              end
            end
          end

          private

          def company
            @company ||= Company.where(organization: current_organization).published.find(params[:company_id])
          end

          def complaint
            @complaint ||= company.complaints.find(params[:id])
          end

          def calls
            @calls ||= paginate(
              CompanyReportedCalls.new(company).query
                .joins(denounced_join)
                .order(Arel.sql("#{ComplaintCall.table_name}.id IS NOT NULL"), Decidim::Forms::Response.arel_table[:created_at])
            )
          end

          def complaint_by_call
            @complaint_by_call ||= company.complaints
                                          .includes(:calls)
                                          .where(ComplaintCall.table_name => { decidim_forms_response_id: calls.map(&:id) })
                                          .flat_map { |complaint| complaint.calls.map { |call| [call.decidim_forms_response_id, complaint] } }
                                          .to_h
          end

          def denounced_join
            responses = Decidim::Forms::Response.arel_table
            complaint_calls = ComplaintCall.arel_table

            responses.join(complaint_calls, Arel::Nodes::OuterJoin)
                     .on(complaint_calls[:decidim_forms_response_id].eq(responses[:id]))
                     .join_sources
          end
        end
      end
    end
  end
end
