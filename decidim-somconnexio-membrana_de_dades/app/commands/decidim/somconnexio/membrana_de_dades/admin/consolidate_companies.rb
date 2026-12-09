# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ConsolidateCompanies < Decidim::Command
          def initialize(form)
            @form = form
          end

          def call
            return broadcast(:invalid) if form.invalid?

            transaction do
              @target = form.target_company || create_target
              consolidate
            end

            broadcast(:ok, target)
          rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
            broadcast(:invalid)
          end

          private

          attr_reader :form, :target

          def companies
            @companies ||= form.companies.to_a
          end

          def create_target
            Decidim.traceability.create!(
              Company,
              form.current_user,
              organization: form.current_organization,
              name: form.name,
              dpo_email: form.dpo_email,
              status: :published
            )
          end

          def consolidate
            Decidim.traceability.perform_action!(:consolidate, target, form.current_user, consolidated_names:) do
              ensure_response_option
              move_aliases
              add_target_aliases
              companies.each { |company| company.reload.destroy! }
            end
          end

          def consolidated_names
            @consolidated_names ||= companies.map(&:name)
          end

          def ensure_response_option
            return if target.included_in_question?

            response_option = form.company_question.response_options.create!(body: target.response_option_body, free_text: false)
            target.update!(response_option:)
          end

          def move_aliases
            companies.flat_map(&:aliases).each { |company_alias| company_alias.update!(company: target) }
          end

          def add_target_aliases
            normalized_name = Company.normalize_name(target.name)
            return if CompanyAlias.exists?(organization: form.current_organization, normalized_name:)

            target.aliases.create!(organization: form.current_organization, normalized_name:)
          end
        end
      end
    end
  end
end
