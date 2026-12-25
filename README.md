# Loan Complaint Explorer

When someone has a problem with a personal loan or a payday loan and the lender does not fix it, they can complain to the Consumer Financial Protection Bureau (CFPB). The agency sends the complaint to the lender and publishes whether the lender answered on time. This Ruby on Rails app loads those complaints, makes them searchable, and shows which lenders are most likely to answer late.

Built with AI pair-programming (Claude Code); I reviewed and ran it.

## What it does

- **Imports every complaint** in the agency's current category for payday, title and personal loans: 45,369 complaints about 1,210 companies, from September 2023 to 23 December 2026. Running the import again adds nothing twice and updates answers that have changed.
- **Ranks lenders fairly.** 183 companies have answered 100% of their settled complaints late, but 172 of those have three or fewer. The ranking uses the low end of a confidence interval (Wilson, 95%), so a company rises only when there is enough evidence.
- **Search** by state, issue, date and lateness, a page for each company with its complaints per month, and a **JSON API** under `/api/v1` with the same filters.

Overall, 4.5% of settled complaints were answered late, and 17 companies account for half of all the late answers.

## Run it

Ruby 3.4 and SQLite are enough; no API key is needed.

```bash
bundle install
bin/rails db:prepare
bin/rails test                         # 19 tests, no network
SMOKE=1 bin/rails complaints:import    # one week of complaints
bin/rails complaints:import            # everything, about six minutes
bin/rails complaints:report            # the numbers in RESULTS.md
bin/rails server                       # then open http://localhost:3000
```

On Windows, put `ruby` in front of `bin/rails`.

## How it is built

| Part | What it does |
|---|---|
| `app/services/cfpb_client.rb` | Reads one window of dates from the public API. Retries timeouts and server errors, and refuses a window that holds more results than one page, so complaints are never lost silently. |
| `app/services/complaint_importer.rb` | Walks month by month and writes in bulk inside a transaction. The agency's complaint id is unique in the database, which is what makes a second run safe. |
| `app/services/late_rate.rb`, `company_ranking.rb` | The confidence interval, and the ranking in one grouped query. |
| `app/controllers/api/v1` | The JSON API: paging, checked dates, and errors as JSON. |

**A detail that matters:** the agency marks a complaint that is still open as on time, because its deadline has not passed. Counting those would make a slow lender look better, so the late share uses settled complaints only.

## Limits

A complaint is one customer's account and has not been verified by the agency. Large lenders get more complaints because they have more customers, so the number of complaints alone says nothing about quality. The app leaves out the customers' written stories.
