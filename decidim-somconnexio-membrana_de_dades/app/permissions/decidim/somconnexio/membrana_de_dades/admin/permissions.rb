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

            allow! if permission_action.action.in?([:read, :update, :consolidate, :sync])
            permission_action
          end
        end
      end
    end
  end
end
