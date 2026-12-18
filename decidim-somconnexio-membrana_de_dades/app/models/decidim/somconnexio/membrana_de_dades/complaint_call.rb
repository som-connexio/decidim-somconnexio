# frozen_string_literal: true

module Decidim
  module Somconnexio
    module MembranaDeDades
      class ComplaintCall < ApplicationRecord
        self.table_name = "decidim_somconnexio_membrana_de_dades_complaint_calls"

        belongs_to :complaint,
                   class_name: "Decidim::Somconnexio::MembranaDeDades::Complaint",
                   foreign_key: :decidim_somconnexio_membrana_de_dades_complaint_id,
                   inverse_of: :calls

        belongs_to :response,
                   class_name: "Decidim::Forms::Response",
                   foreign_key: :decidim_forms_response_id

        validates :decidim_forms_response_id, uniqueness: true
      end
    end
  end
end
