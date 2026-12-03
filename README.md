# CUHK Lost & Found

A Ruby on Rails web application for reporting and browsing found items on campus and managing claims for their return.

## Team and topic

| Member | Student ID |
| --- | --- |
| Lam Man Hei | 1155236243 |
| Lam Wai Kong | 1155235881 |

**Topic:** A CUHK campus lost-and-found application that connects item finders, claimants, facility staff, and administrators.

## Implemented features

- Browse, search, sort, filter, and paginate found items by facility, category, status, and date.
- Submit and track claims; staff and administrators can review claims and approve or reject them.
- Role-based access for general users, facility staff, and administrators. Staff access is limited to their facility.
- Administrators can manage facilities, users, staff accounts, and found items.
- Item photo uploads accept JPEG, PNG, and WebP files up to 5 MB.
- Administrators can publish and delete announcements. Up to three announcements can be active at once; they cannot be edited.
- The homepage includes expandable announcements, policies, key contacts, and claim-process guidance.
- Account registration, login, remember-me, password visibility, and account locking. Forgotten-password requests are handled manually through the administrator.
- Responsive interface using the project's purple and gold theme.

## Known limitations

- The service currently covers libraries and the Sport Centre. For items lost at other facilities or buildings, contact that facility's office directly.
- Password resets are not automated. Users must email the administrator with their account name and registered email; they should not email a password.
- Announcements are limited to three active entries and cannot be edited.
- The app is not deployed yet.

## Runtime and data stores

- Ruby 3.3.8 (`lost_and_found_app/.ruby-version`)
- Rails 7.1.6
- Bundler 4.0.23 (verified local environment)
- SQLite for development and test; PostgreSQL for production, configured through `DATABASE_URL`
- Google Chrome is required for Selenium system tests.
- Rails Import Maps are used; a separate JavaScript package manager is not required for the standard setup.

## Setup, seed, and run

From the repository root:

```sh
cd lost_and_found_app
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open [http://localhost:3000](http://localhost:3000). Seeding creates demo facilities, accounts, items, and claims. Seed passwords are for local development only and must not be used in a deployed environment.

### Demo accounts

The following accounts are created by `bin/rails db:seed`. Staff examples cover two organizations.

| Role | Organization | Email | Password |
| --- | --- | --- | --- |
| Administrator | — | `admin@example.com` | `ABCabc123!@#` |
| General user | — | `user1@example.com` | `ABCabc123!@#` |
| Staff | University Library | `staff.ulib@example.com` | `ABCabc123!@#` |
| Staff | University Sport Centre | `staff.usc@example.com` | `ABCabc123!@#` |

## Deployment

**Deployed URL:** Not deployed.

## Testing and development evidence

Run the Rails Minitest suite, including model and controller tests:

```sh
cd lost_and_found_app
bin/rails test
```

Run browser-based system tests (Google Chrome required):

```sh
bin/rails test:system
```

Run the Cucumber behavior suite:

```sh
bin/cucumber
```

Run the supplementary RSpec suite:

```sh
bundle exec rspec
```

Latest local verification:

- Rails Minitest: **76 runs, 307 assertions, 0 failures**.
- Rails system tests: **33 runs, 115 assertions, 0 failures**.
- Cucumber: **12 scenarios, 146 steps, 0 failures**.
- RSpec: **47 examples, 0 failures**.

RSpec and Cucumber clear application data from the shared test database before their suites start, so existing Minitest fixture data cannot affect the one-administrator validation. SimpleCov coverage is **75.72% for RSpec alone (365/482 lines)** and **50.82% for Cucumber alone (245/482 lines)**; neither is total application coverage. Both suites share `coverage/.resultset.json`, so running one after the other without clearing that file merges their results. For an isolated RSpec result, run from `lost_and_found_app`:

```sh
rm -f coverage/.resultset.json coverage/.resultset.json.lock
bundle exec rspec
```

For an isolated Cucumber result, clear the result file before running:

```sh
rm -f coverage/.resultset.json coverage/.resultset.json.lock
bin/cucumber
```

The HTML report is generated at `lost_and_found_app/coverage/index.html`.

**CI:** CI is not configured yet, so there is no run link for this submission. Check the [GitHub Actions page](https://github.com/Lemona0403/csci3100-project/actions); add a link to the submitted-version run when CI is set up.

### TDD/BDD example

**User story:** As an administrator, I can publish up to three announcements and delete an old announcement to make room for a new one.

- [`test/models/announcement_test.rb`](lost_and_found_app/test/models/announcement_test.rb) checks the three-announcement limit and that a slot becomes available after deletion.
- [`test/controllers/announcements_controller_test.rb`](lost_and_found_app/test/controllers/announcements_controller_test.rb) checks the limit and administrator-only create/delete access.
- [`test/system/home_test.rb`](lost_and_found_app/test/system/home_test.rb) exercises the administrator's publish/delete workflow through the management UI.
- The behavior is implemented by [`Announcement`](lost_and_found_app/app/models/announcement.rb), [`Admin::AnnouncementsController`](lost_and_found_app/app/controllers/admin/announcements_controller.rb), and the announcement management views.

### Reused code and shared baseline

- The application uses Rails scaffold-generated CRUD structure and conventions as a starting point for resources such as items and facilities; the project customizes that code.
- Authentication uses Devise. Hotwire (Turbo and Stimulus), Active Storage, and other dependencies are used as libraries rather than copied into the repository.
- **Approved shared-baseline record:** N/A; the team confirmed there is no record to include.

## Application structure

The Rails app and its detailed configuration are in [`lost_and_found_app/`](lost_and_found_app/).
