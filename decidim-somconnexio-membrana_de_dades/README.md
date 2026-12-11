# Decidim::SomConnexio

Custom module Membrana de Dades for Som Connexio.

# Configuration

| Environment variable | Description | Default |
|---|---|---|
| `MEMBRANA_DE_DADES_COMPANY_QUESTION_ID` | ID of the `Decidim::Forms::Question` (single option) in the survey where participants select the company that called them. Its response options and the "Other" free text answers are used to build the companies table. | none |

Example:

```
MEMBRANA_DE_DADES_COMPANY_QUESTION_ID=123 bin/rails s
```

It can also be set from an initializer:

```ruby
Decidim::Somconnexio::MembranaDeDades.company_question_id = 123
```

# Synchronizing companies

Admins can click "Synchronize companies" in the companies table to register, in a background job, a published company for each response option of the company question and a pending company for each new "Other" free text answer.

The same job can be run from the console:

```
bin/rails decidim_somconnexio_membrana_de_dades:sync_companies
```

# Running specs:

From the main folder (one below this)

```
bundle exec rspec decidim-somconnexio-membrana_de_dades
```