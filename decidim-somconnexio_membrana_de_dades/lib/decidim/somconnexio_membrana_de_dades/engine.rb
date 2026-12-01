# frozen_string_literal: true

module Decidim
  module SomconnexioMembranaDeDades
    class Engine < ::Rails::Engine
      isolate_namespace Decidim::SomconnexioMembranaDeDades

        paths["db/migrate"] = nil
        paths["lib/tasks"] = nil
      end
    end
  end
end
