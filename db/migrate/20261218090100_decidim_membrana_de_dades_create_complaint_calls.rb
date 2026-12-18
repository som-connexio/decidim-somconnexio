# frozen_string_literal: true

class DecidimMembranaDeDadesCreateComplaintCalls < ActiveRecord::Migration[8.1]
  def change
    create_table :decidim_somconnexio_membrana_de_dades_complaint_calls do |t|
      t.references :decidim_somconnexio_membrana_de_dades_complaint,
                   null: false,
                   foreign_key: { to_table: :decidim_somconnexio_membrana_de_dades_complaints, on_delete: :cascade },
                   index: { name: "index_membrana_de_dades_complaint_calls_on_complaint_id" }
      t.references :decidim_forms_response,
                   null: false,
                   foreign_key: { to_table: :decidim_forms_responses },
                   index: { name: "index_membrana_de_dades_complaint_calls_on_response_id", unique: true }

      t.timestamps
    end
  end
end
