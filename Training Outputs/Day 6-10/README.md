# Event Manager

Create, view, edit, and delete events in this Rails training app.

- Day 6 added PostgreSQL-backed event CRUD.
- Day 7 added Tailwind styling and sorted events by start time.

With PostgreSQL running, open this directory in your Rails environment and run:

```sh
bundle install
bin/rails db:prepare
bin/rails tailwindcss:build
bin/rails server
```

Open [localhost:3000](http://localhost:3000). The local PostgreSQL role needs permission to create the development and test databases.

Run the scaffold tests with `bin/rails test`.
