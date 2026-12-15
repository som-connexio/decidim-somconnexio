# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module AdminLog
        module ValueTypes
          class CategoryPresenter < Decidim::Log::ValueTypes::DefaultPresenter
            def present
              return unless value
              return category.name if category

              I18n.t("not_found", id: value, scope: "decidim.somconnexio.membrana_de_dades.admin_log.value_types.category_presenter")
            end

            private

            def category
              @category ||= CompanyCategory.find_by(id: value)
            end
          end
        end
      end
    end
  end
end
