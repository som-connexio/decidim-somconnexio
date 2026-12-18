# frozen_string_literal: true

class DecidimMembranaDeDadesAddEmailToComplaints < ActiveRecord::Migration[8.1]
  def change
    change_table :decidim_somconnexio_membrana_de_dades_complaints, bulk: true do |t|
      t.string :email_to
      t.string :email_subject
      t.text :email_body
    end
  end
end
