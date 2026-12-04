# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class RegisterPendingCompany < Decidim::Command
        def initialize(questionnaire, session_token)
          @questionnaire = questionnaire
          @session_token = session_token
        end

        def call
          return broadcast(:invalid) unless registrable?

          companies = custom_names.filter_map { |name| register(name) }

          broadcast(:ok, companies)
        end

        private

        attr_reader :questionnaire, :session_token

        def registrable?
          session_token.present? && company_question.present? && organization.present?
        end

        def company_question
          return if MembranaDeDades.company_question_id.blank?

          @company_question ||= questionnaire&.questions&.find_by(id: MembranaDeDades.company_question_id)
        end

        def organization
          @organization ||= questionnaire.questionnaire_for.try(:organization)
        end

        def custom_names
          names = company_question.responses
                                  .where(session_token:)
                                  .joins(choices: :response_option)
                                  .where(decidim_forms_response_options: { free_text: true })
                                  .where.not(decidim_forms_response_choices: { custom_body: [nil, ""] })
                                  .pluck("decidim_forms_response_choices.custom_body")

          names.map(&:squish).compact_blank.uniq { |name| Company.normalize_name(name) }
        end

        def register(name)
          normalized_name = Company.normalize_name(name)
          return if alias_taken?(normalized_name)

          ActiveRecord::Base.transaction(requires_new: true) do
            company = Company.create!(
              organization:,
              name: { organization.default_locale => name },
              status: :pending
            )
            company.aliases.create!(organization:, normalized_name:)
            company
          end
        rescue ActiveRecord::RecordNotUnique
          nil
        rescue ActiveRecord::RecordInvalid => e
          return if alias_taken_error?(e.record)

          Rails.logger.error("[MembranaDeDades] Pending company \"#{name}\" not registered: #{e.message}")
          nil
        end

        def alias_taken_error?(record)
          record.is_a?(CompanyAlias) && record.errors.of_kind?(:normalized_name, :taken)
        end

        def alias_taken?(normalized_name)
          CompanyAlias.exists?(organization:, normalized_name:)
        end
      end
    end
  end
end
