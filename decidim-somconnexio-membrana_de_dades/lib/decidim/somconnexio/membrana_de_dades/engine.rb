# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class Engine < ::Rails::Engine
        isolate_namespace Decidim::Somconnexio::MembranaDeDades

        paths["db/migrate"] = nil
        paths["lib/tasks"] = nil
      end
    end
  end
end
