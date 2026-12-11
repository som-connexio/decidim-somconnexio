# frozen_string_literal: true

$LOAD_PATH.push File.expand_path("lib", __dir__)

Gem::Specification.new do |s|
  s.version = "1.0"
  s.authors = ["Elvia Benedith"]
  s.email = ["elvia@pokecode.net"]
  s.license = "AGPL-3.0"
  s.homepage = ""
  s.required_ruby_version = ">= 3.4"

  s.name = "decidim-somconnexio-membrana_de_dades"
  s.summary = "Decidim Somconnexio Membrana De Dades extension"
  s.description = ""

  s.files = Dir["{app,config,db,lib}/**/*", "LICENSE-AGPLv3.txt", "Rakefile", "README.md"]
end
