# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompanyForm < Decidim::Form
          include CompanyNameUniqueness

          attribute :name, String
          attribute :dpo_email, String
          attribute :legal_name, String
          attribute :category, String

          validates :name, presence: true
          validates :dpo_email, presence: true, "valid_email_2/email": true
          validate :name_uniqueness

          def map_model(model)
            self.category = model.category&.name
          end

          private

          def name_uniqueness_excluded_ids
            [id].compact
          end
        end
      end
    end
  end
end
