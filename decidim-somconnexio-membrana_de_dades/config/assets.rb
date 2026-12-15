# frozen_string_literal: true

base_path = File.expand_path("..", __dir__)

Decidim::Shakapacker.register_path("#{base_path}/app/packs")
Decidim::Shakapacker.register_entrypoints(
  decidim_somconnexio_membrana_de_dades: "#{base_path}/app/packs/entrypoints/decidim_somconnexio_membrana_de_dades.js",
  decidim_somconnexio_membrana_de_dades_admin: "#{base_path}/app/packs/entrypoints/decidim_somconnexio_membrana_de_dades_admin.js"
)
