# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      module Admin
        class CompaniesController < ApplicationController
          before_action { enforce_permission_to :read, :company }

          def index; end
        end
      end
    end
  end
end
