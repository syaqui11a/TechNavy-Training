# Event Manager

Create, view, edit, and delete events in this Rails training app.

- Day 6 added PostgreSQL-backed event CRUD.
- Day 7 added Tailwind styling and sorted events by start time.
- Day 8 added validated agenda items linked to each event and displayed on its detail page.
- Day 9 added sign-in, sign-out, and protected event routes.
- Day 10 added nested agenda forms and automatic trimming of event titles.

With PostgreSQL running, open this directory in your Rails environment and run:

```sh
bundle install
bin/rails db:prepare
bin/rails tailwindcss:build
bin/rails server
```

Open [localhost:3000](http://localhost:3000). The local PostgreSQL role needs permission to create the development and test databases.

Create a local user in `bin/rails console` using your own email and a password, then sign in through the app.

```ruby
User.create!(email_address: "student@example.com", password: "replace-with-your-own-password")
```

Run the tests with `bin/rails test`.

## Demo

1. Sign in and choose **New event**.
2. Enter an event title, select **Add agenda item**, and enter an item title and start time. Save and check the event detail page.
3. Edit the event to update an agenda item or mark it for removal. To see validation feedback, submit a new agenda item with a title and no start time.
4. Delete the event and sign out. Opening the event list again should redirect to sign-in.

## Production setup

Set `RAILS_ENV=production`, `DATABASE_URL` for the production PostgreSQL database, and a strong `SECRET_KEY_BASE` through your host's secret settings. Configure the host to terminate HTTPS and forward requests to Rails.

```sh
bundle install
bin/rails assets:precompile
bin/rails db:prepare
bin/rails server -b 0.0.0.0
```

Provision the demo account through the production Rails console using the same command as for local setup. Use a password chosen for that environment.
