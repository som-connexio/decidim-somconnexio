# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class Permissions < Decidim::DefaultPermissions
          def permissions
            return permission_action unless permission_action.scope == :admin
            return permission_action unless user&.admin?

            case permission_action.subject
            when :company then company_permissions
            when :complaint then complaint_permissions
            end

            permission_action
          end

          private

          def company_permissions
            allow! if permission_action.action.in?([:read, :consolidate, :sync])
            allow! if permission_action.action == :update && company&.published?
          end

          def complaint_permissions
            allow! if permission_action.action.in?([:read, :create]) && company&.published?
          end

          def company
            @company ||= context.fetch(:company, nil)
          end
        end
      end
    end
  end
end
