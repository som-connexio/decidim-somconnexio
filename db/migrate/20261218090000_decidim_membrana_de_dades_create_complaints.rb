# frozen_string_literal: true

class DecidimMembranaDeDadesCreateComplaints < ActiveRecord::Migration[8.1]
  def change
    create_table :decidim_somconnexio_membrana_de_dades_complaints do |t|
      t.references :decidim_organization,
                   null: false,
                   foreign_key: { to_table: :decidim_organizations },
                   index: { name: "index_membrana_de_dades_complaints_on_organization_id" }
      t.references :decidim_somconnexio_membrana_de_dades_company,
                   null: false,
                   foreign_key: { to_table: :decidim_somconnexio_membrana_de_dades_companies },
                   index: false
      t.integer :number, null: false

      t.timestamps
    end

    add_index :decidim_somconnexio_membrana_de_dades_complaints,
              [:decidim_somconnexio_membrana_de_dades_company_id, :number],
              unique: true,
              name: "index_membrana_de_dades_complaints_on_company_and_number"
  end
end
