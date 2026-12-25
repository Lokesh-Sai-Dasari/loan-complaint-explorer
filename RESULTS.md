# Results

Run on 2026-12-25 on a Windows 11 laptop (Intel i7-11800H) with Ruby 3.4.13, Rails 8.1.4.1 and SQLite.

| Command | Result |
|---|---|
| `bin/rails test` | 19 runs, 38 assertions, 0 failures |
| `SMOKE=1 bin/rails complaints:import` | fetched 540, added 540, 2.6 s |
| `bin/rails complaints:import` | fetched 45,369, added 44,829 (the smoke run had added the first 540), skipped 0, 345.5 s |
| `bin/rails complaints:import` again | fetched 45,369, **added 0**, 87.4 s |

Most of the import time is waiting for the agency's API, so it varies.

`bin/rails complaints:report`:

- 45,369 complaints, 45,369 distinct ids, 1,210 companies, received 2023-09-01 to 2026-12-23
- 44,535 settled, 2,019 answered late (4.53%), by 377 companies
- 183 companies are 100% late; 172 of them have three or fewer settled complaints
- 17 companies account for half of all late answers

`bin/rails complaints:bench` (median of 101 runs, first page of 50 complaints):

| Search | Without indexes | With indexes |
|---|---|---|
| One company | 2.26 ms | 0.94 ms |
| One state | 2.36 ms | 0.89 ms |
| One month | 5.02 ms | 0.98 ms |

At this size the searches are fast either way. I did not test how they behave on a much larger table.

The running server was checked by hand: the front page, a company page, a filtered search and the API answered 200, and a bad date answered 422 with an explanation.
