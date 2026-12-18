# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class AdminEngine < ::Rails::Engine
        isolate_namespace Decidim::Somconnexio::MembranaDeDades::Admin

        paths["db/migrate"] = nil
        paths["lib/tasks"] = nil

        routes do
          resources :companies, only: [:index, :edit, :update] do
            resources :complaints, only: [:index, :show, :new, :create]
          end
          resource :companies_synchronization, only: [:create]
          resource :companies_consolidation, only: [:new, :create]

          root to: "companies#index"
        end

        initializer "decidim_somconnexio_membrana_de_dades.mount_admin_engine" do
          Decidim::Core::Engine.routes do
            extend Decidim::Routes::LocaleRedirects

            scope "/:locale", **locale_scope_options do
              mount Decidim::Somconnexio::MembranaDeDades::AdminEngine,
                    at: "/admin/membrana_de_dades",
                    as: "decidim_admin_membrana_de_dades"
            end
          end
        end

        initializer "decidim_somconnexio_membrana_de_dades.register_icons" do
          Decidim.icons.register(name: "stack-line", icon: "stack-line", category: "system", description: "Membrana de dades", engine: :admin)
        end

        initializer "decidim_somconnexio_membrana_de_dades.admin_menu" do
          Decidim.menu :admin_menu do |menu|
            menu.add_item :membrana_de_dades,
                          I18n.t("menu.membrana_de_dades", scope: "decidim.admin"),
                          decidim_admin_membrana_de_dades.companies_path,
                          icon_name: "stack-line",
                          position: 5.8,
                          active: is_active_link?(decidim_admin_membrana_de_dades.companies_path, :inclusive),
                          if: defined?(current_user) && current_user&.read_attribute("admin")
          end
        end
      end
    end
  end
end
