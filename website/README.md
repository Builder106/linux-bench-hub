# LinuxBenchHub website

The Rails app reads the latest Phoronix XML for each distribution and architecture through [`Capture`](app/models/capture.rb). It serves comparison tables, individual benchmark views, and per-distribution pages.

## Run locally

From `website/`, install the Ruby dependencies and start Rails. The app is served at `http://localhost:3000`.

```bash
bundle install
bin/rails server
```

Run the Rails tests with `bundle exec rake test`.

## Export the site

```bash
bin/rails export:static
```

The [export task](lib/tasks/export.rake) writes rendered pages and assets to `export/`. The [Vercel configuration](../vercel.json) serves that directory. See the [design guide](design/README.md) for the artwork sources.
