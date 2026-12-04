# Decidim::SomConnexio

Custom module Membrana de Dades for Som Connexio.

Run with:

```ruby
WITH_MEMBRANA_DE_DADES=1 bin/rails s
```

# Configuration

| Environment variable | Description | Default |
|---|---|---|
| `MEMBRANA_DE_DADES_COMPANY_QUESTION_ID` | ID of the `Decidim::Forms::Question` (single option) in the survey where participants select the company that called them. Its response options and the "Other" free text answers are used to build the companies table. | none |

Example:

```
WITH_MEMBRANA_DE_DADES=1 MEMBRANA_DE_DADES_COMPANY_QUESTION_ID=123 bin/rails s
```

It can also be set from an initializer:

```ruby
Decidim::Somconnexio::MembranaDeDades.configure do |config|
  config.company_question_id = 123
end
```

# Running specs:

From the main folder (one below this)

```
WITH_MEMBRANA_DE_DADES=1 bundle exec rspec decidim-somconnexio-membrana_de_dades
```