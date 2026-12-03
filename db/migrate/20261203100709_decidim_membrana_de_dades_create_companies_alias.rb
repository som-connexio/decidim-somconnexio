# frozen_string_literal: true

class DecidimMembranaDeDadesCreateCompaniesAlias < ActiveRecord::Migration[8.1]
  def change
    create_table :decidim_somconnexio_membrana_de_dades_company_aliases do |t|
      t.references :decidim_somconnexio_membrana_de_dades_company,
                   null: false,
                   foreign_key: { to_table: :decidim_somconnexio_membrana_de_dades_companies },
                   index: { name: "index_membrana_de_dades_company_aliases_on_company_id" }
      t.string :normalized_name

      t.timestamps
    end
  end
end
