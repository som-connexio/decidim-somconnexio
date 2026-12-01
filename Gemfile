# frozen_string_literal: true

source "https://rubygems.org"

ruby RUBY_VERSION

ruby RUBY_VERSION
DECIDIM_VERSION = { github: "openpoke/decidim", branch: "0.32-backports" }.freeze

gem "decidim", DECIDIM_VERSION

gem "decidim-action_delegator", github: "openpoke/decidim-module-action_delegator", branch: "main"
gem "decidim-decidim_awesome", github: "decidim-ice/decidim-module-decidim_awesome", branch: "main"
gem "decidim-elections", DECIDIM_VERSION
gem "decidim-odoo", github: "openpoke/decidim-module-odoo", branch: "main"
gem "decidim-pokecode", github: "openpoke/decidim-module-pokecode", branch: "main"
gem "decidim-term_customizer", github: "openpoke/decidim-module-term_customizer", branch: "main"
# Somconnexio Membrana De Dades gem local
gem "decidim-somconnexio_membrana_de_dades", path: "decidim-somconnexio_membrana_de_dades", require: false

gem "bootsnap", "~> 1.7"
gem "omniauth-keycloak", "~> 1.5"
gem "puma", ">= 6.3.1"

group :development, :test do
  gem "byebug", "~> 11.0", platform: :mri

  gem "brakeman"
  gem "decidim-dev", DECIDIM_VERSION
end

group :development do
  gem "letter_opener_web"
  gem "web-console"
end
