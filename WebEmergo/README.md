# WebEmergo

Rails application for the two-player Emergo game. The Ruby game engine is in
`app/models`; the browser interface uses Rails views and Turbo refreshes.

## Local setup

Run commands from this directory. Use Ruby 3.3.5, as specified in `.ruby-version`,
and Bundler 2.5.16, as recorded in `Gemfile.lock`. System Ruby 2.6 cannot run this
Rails application. SQLite is the configured database.

```bash
ruby --version
gem install bundler -v 2.5.16
bundle install
bin/rails db:prepare
bin/rails server
```

Open `http://localhost:3000`. Create two distinct accounts and sign in using two
browser profiles or a regular and private window. Challenge the second account,
accept the invitation there, and open the game on both sides. White moves first.
The Rules link explains board notation and gameplay.

Development databases are stored in `storage/development.sqlite3`. Keep the
`storage` directory writable. `db:prepare` creates or migrates the database;
`db:reset` deletes existing game/account data and is not part of normal startup.

## Tests

Run the complete Rails suite against the separate test database:

```bash
RAILS_ENV=test bin/rails db:prepare
bin/rails test
```

The display and game-engine tests can also run independently of Rails:

```bash
ruby test/helpers/game_result_display_test.rb
ruby test/models/emergo_session_test.rb
```

These isolated tests do not replace checking two browsers, authentication,
database persistence and live updates through the Rails application.

## Course-server startup

Deploy to `cis3260.socs.uoguelph.ca` using the group's assigned port. On the server,
select the required Ruby version, enter this directory, install dependencies and
prepare the database before starting Rails. The assigned port is 36010:

```bash
bin/rails server -b 0.0.0.0 -p 36010
```

The expected address is `http://cis3260.socs.uoguelph.ca:36010/`. Live deployment
has not yet been verified. The root README records deployment status and the
required design/code provenance.

Development Action Cable uses an in-process adapter, so use one Rails process
for a development-mode demonstration. Production uses Solid Cable and the
separate cable database configured in `config/database.yml`. A production run
also requires the environment's secret key, database preparation and compiled
assets; keep credentials out of the repository. Verify game updates in both
browsers in the chosen deployment environment.

Rails command reference: <https://guides.rubyonrails.org/v8.1/command_line.html>.
