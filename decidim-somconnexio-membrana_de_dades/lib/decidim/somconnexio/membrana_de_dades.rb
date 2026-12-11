# frozen_string_literal: true

require "decidim/somconnexio/membrana_de_dades/admin"
require "decidim/somconnexio/membrana_de_dades/engine"
require "decidim/somconnexio/membrana_de_dades/admin_engine"

module Decidim
  module Somconnexio
    module MembranaDeDades
      mattr_reader :config, instance_accessor: false, default: ActiveSupport::OrderedOptions.new

      def self.configure
        yield config
      end

      def self.config_accessor(name)
        config[name] = yield if block_given?
        singleton_class.delegate name, :"#{name}=", to: :config
      end

      config_accessor :company_question_id do
        ENV["MEMBRANA_DE_DADES_COMPANY_QUESTION_ID"].presence&.to_i
      end

      config_accessor :default_company_categories do
        %w(Telecos Seguros)
      end
    end
  end
end
