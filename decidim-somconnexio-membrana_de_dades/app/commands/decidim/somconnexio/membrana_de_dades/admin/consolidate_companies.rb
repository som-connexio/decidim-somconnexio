# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ConsolidateCompanies < Decidim::Command
          include Decidim::TranslatableAttributes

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
            @consolidated_names ||= companies.map { |company| translated_attribute(company.name) }
          end

          def ensure_response_option
            return if target.included_in_question?

            response_option = form.company_question.response_options.create!(body: target.name, free_text: false)
            target.update!(response_option:)
          end

          def move_aliases
            companies.flat_map(&:aliases).each { |company_alias| company_alias.update!(company: target) }
          end

          def add_target_aliases
            names = target.name.except("machine_translations").values.grep(String)
            normalized_names = names.map { |name| Company.normalize_name(name) }.compact_blank.uniq
            taken_names = CompanyAlias.where(organization: form.current_organization, normalized_name: normalized_names).pluck(:normalized_name)

            (normalized_names - taken_names).each do |normalized_name|
              target.aliases.create!(organization: form.current_organization, normalized_name:)
            end
          end
        end
      end
    end
  end
end
