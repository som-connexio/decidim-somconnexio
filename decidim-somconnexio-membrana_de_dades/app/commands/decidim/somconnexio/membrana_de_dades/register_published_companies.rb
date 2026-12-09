# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class RegisterPublishedCompanies < Decidim::Command
        def initialize(question)
          @question = question
        end

        def call
          return broadcast(:invalid) if organization.blank?

          companies = unregistered_options.filter_map { |option| register(option) }

          broadcast(:ok, companies)
        end

        private

        attr_reader :question

        def organization
          @organization ||= question&.questionnaire&.questionnaire_for.try(:organization)
        end

        def unregistered_options
          question.response_options
                  .where(free_text: [false, nil])
                  .where.not(id: Company.where(organization:).where.not(decidim_forms_response_option_id: nil).select(:decidim_forms_response_option_id))
        end

        def register(option)
          ActiveRecord::Base.transaction(requires_new: true) do
            company = Company.create!(
              organization:,
              name: option_name(option),
              status: :published,
              response_option: option
            )
            available_alias_names(option).each do |normalized_name|
              company.aliases.create!(organization:, normalized_name:)
            end
            company
          end
        rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique => e
          Rails.logger.error("[MembranaDeDades] Published company for response option #{option.id} not registered: #{e.message}")
          nil
        end

        def option_name(option)
          body = option.body.to_h
          body[organization.default_locale.to_s].presence || body.values.grep(String).find(&:present?)
        end

        def available_alias_names(option)
          normalized_names = option.body.to_h.values.grep(String).map { |name| Company.normalize_name(name) }.compact_blank.uniq
          normalized_names - CompanyAlias.where(organization:, normalized_name: normalized_names).pluck(:normalized_name)
        end
      end
    end
  end
end
