# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class Permissions < Decidim::DefaultPermissions
          def permissions
            return permission_action unless permission_action.scope == :admin
            return permission_action unless user&.admin?
            return permission_action unless permission_action.subject == :company

            allow! if permission_action.action.in?([:read, :consolidate, :sync])
            allow! if permission_action.action == :update && company&.published?
            permission_action
          end

          private

          def company
            @company ||= context.fetch(:company, nil)
          end
        end
      end
    end
  end
end
