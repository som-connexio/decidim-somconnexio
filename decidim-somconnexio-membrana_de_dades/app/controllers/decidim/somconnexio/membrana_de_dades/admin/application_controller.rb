# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class ApplicationController < Decidim::Admin::ApplicationController
          protected

          def permission_class_chain
            [Decidim::Somconnexio::MembranaDeDades::Admin::Permissions] + super
          end

          def user_has_no_permission_path
            decidim.root_path
          end

          def user_not_authorized_path
            decidim.root_path
          end
        end
      end
    end
  end
end
