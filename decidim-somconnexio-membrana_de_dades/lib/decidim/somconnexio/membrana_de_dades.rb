# frozen_string_literal: true

require "decidim/somconnexio/membrana_de_dades/admin"
require "decidim/somconnexio/membrana_de_dades/engine"
require "decidim/somconnexio/membrana_de_dades/admin_engine"

module Decidim
  module Somconnexio
    module MembranaDeDades
      mattr_accessor :company_question_id, default: Decidim::Env.new("MEMBRANA_DE_DADES_COMPANY_QUESTION_ID").presence&.to_i

      mattr_accessor :default_company_categories, default: %w(Telecos Seguros)
    end
  end
end
