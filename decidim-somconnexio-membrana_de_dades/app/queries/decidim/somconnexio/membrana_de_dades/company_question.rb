# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class CompanyQuestion < Decidim::Query
        def self.for(organization)
          new(organization).query
        end

        def initialize(organization, question_id: MembranaDeDades.company_question_id)
          @organization = organization
          @question_id = question_id
        end

        def query
          return if question_id.blank? || organization.blank?

          question = Decidim::Forms::Question.find_by(id: question_id)
          question if question&.questionnaire&.questionnaire_for.try(:organization) == organization
        end

        private

        attr_reader :organization, :question_id
      end
    end
  end
end
