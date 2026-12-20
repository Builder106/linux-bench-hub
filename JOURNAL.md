# JOURNAL: LinuxBenchHub

> random notes on decisions, pivots, bugs, and whatever else is worth remembering later.
> newest stuff at the top.

## 2026-11-14: added Perfetto and FlameGraph stack export #feature #milestone #decision

wrote an offline Ruby exporter and `bin/lbh-export-trace` for `perf script` call stacks. outputs either Perfetto Chrome JSON (keeping thread instant samples, CPU IDs, timestamps, and stack args) or folded stacks for FlameGraph.

sampling stays opt-in on the benchmark host since existing PTS XML and telemetry counters have no stacks and profiling adds overhead. mixed event populations need explicit selection and unsupported inputs fail closed instead of guessing function durations.

## 2026-11-07: landed November 2026 captures and decoupled missing-run tests #decision #testing

merged the November 1, 2026 captures into `main`. Fedora finished every workload this time, which broke old integration tests that expected September's missing Fedora runs and older EPYC 9V74 / Linux 6.17 numbers :/

decoupled missing-run UI tests in `PagesControllerTest`, `BenchmarksControllerTest`, and `TestsControllerTest` using `with_stubbed_captures` so they don't break every time a distro actually finishes, updated live assertions to EPYC 7763 / Linux 7.0, and refreshed `website/export/` for Vercel.

## 2026-11-06: added backend cross-kernel regression comparison #feature #milestone #decision

added `bin/lbh-compare-kernels` and a standalone Ruby library to compare single-system PTS sample traces. metrics match on exact profile version, app version, args, description, unit, and direction, flagging regressions past a configurable 5% default tolerance without claiming statistical significance.

requires matching architecture, hardware, userland, and PTS version, and prints warnings about shared-host noise since users still need to check telemetry seperately.

## 2026-11-06: added hardware telemetry and thermal throttling checks #feature #milestone

added procfs/sysfs telemetry and optional `perf stat` PMU counting to the Ruby dispatcher and CLI. thermal evidence reports three states: observed throttling, stable counters, or unverified when sensors are missing or reset.

ditched the old frequency-collapse heuristic since per-core frequencies alone don't prove thermal throttling, and Docker/SSH dispatches report unavailable instead of accidentally measuring the orchestrator.

## 2026-11-06: pinned automated capture storage paths #decision #testing

tested the pinned PTS suite against Ubuntu 26.04's PHP 8.5 runtime and hit a quirk where non-root PTS falls back to the user's real home dir unless you give it absolute install and result paths.

pinned dispatch test fixtures to an archived capture so future disk captures don't break test assumptions.

## 2026-11-06: built automated workload dispatch for CPU, memory, and disk #feature #milestone

built the v1.1 workload dispatcher (`lib/linux_bench_hub/workload_dispatch/` and `bin/lbh-dispatch`) for C-Ray, Tinymembench, and Flexible I/O Tester across local runs, Docker distros (Ubuntu 26.04, Fedora 44, Debian 13), SSH targets, and simulated runs.

workloads run non-interactively with pre-seeded response streams and preflight checks so missing tools or prompt drift fail fast, outputting `manifest.json` and `composite.xml`.

## 2026-10-23: restored system-aware light and dark themes #decision

site was stuck in dark mode even though the Rails app still had an unused toggle script lying around. hooked it back up to follow system color scheme by default while letting visitors override it in local storage.

## 2026-10-23: allowed manual workflow_dispatch deploys after bot merges #incident #decision

PR #26 merged via GitHub Actions' auto-merge token, which suppresses downstream `main` push workflows, leaving the live site on the old export even though checks passed :/ added `workflow_dispatch` on `main` so deploys can be kicked off manually after bot merges.

## 2026-10-23: ran the required container check on PRs too #incident #decision

PR #26 wouldn't auto-merge after passing checks because branch protection required `Build & Push to GHCR`, which only ran on pushes to `main`. added a PR build check under that same name without pushing to GHCR.

## 2026-10-23: narrowed the R syntax CI install #incident #fix

PR #26's R syntax job kept timing out while `setup-r` was pulling 172 packages (fonts, dev tools, everything) before even touching our three R scripts. switched it to Ubuntu's `r-base-core` without recommended packages.

## 2026-10-23: polished the comb layout for phones #decision #testing

final review caught small Ubuntu labels fading into the glass tiles, tiny plot marks on phones, and cramped ledger rows. sampled the rendered tile colors and brightened the orange for small Ubuntu text, bumped phone mark sizes, and gave ledger rows more breathing room.

## 2026-10-23: moved ledger rows to match the comb #decision #incident

ledger holds both kernel cells beside its tables now, with one row per comb cell and the best mean marked per machine (never across x86_64 and arm64).

also switched test names from `<caption>` to `<h2>` because GSAP Flip mismeasured boxes inside `<caption>` and started the text at 2x its offset.

## 2026-10-23: rebuilt the showcase as a honeycomb #decision #pivot

old showcase numbers had gone stale and contradictory (banner still said Ubuntu 24.04 / Fedora 41 / Debian 12, `ubuntu.md` held an arm64 capture, and Markdown writeups were never regenerated by the capture workflow). wired the site to read `composite-latest.xml` directly through `Capture` and dropped writeups from the render path.

settled on a flat-top honeycomb inspired by the old hex tiles: the middle kernel cell touches all three distro columns, which matches Docker sharing one host kernel while differing in userland. rejected a measuring-rule motif and a layered dashboard stack. hex tiles are Blender renders (`design/blender/comb_tiles.py`), lattice is Glaxnimate, and GSAP handles motion.

## 2026-10-03: consolidated benchmark publishing into an auto-merging PR flow #decision #fix

merged the separate x86 and arm64 publish jobs in `capture-benchmarks.yml` into one downstream job that waits for all matrices and commits artifacts atomically. on `main`, it opens an auto-merging PR so branch protection stays happy without blocking monthly captures.

## 2026-08-23: pushed Rails SimpleCov to 100% lines and branches #milestone #testing

brought Rails SimpleCov up from 96.09% lines / 65.78% branches to 100% by covering controller error/comparison paths, helper thresholds, and parser fallbacks, and locked the 100% gate in the test helper.

## 2026-08-07: built the cross-distro comparison matrix and updated roadmap #milestone #feature #docs

built the cross-distro comparison view (`BenchmarksController#compare` + `TrendHelper`), documented PTS test specs in `docs/BENCHMARK_SPECIFICATION.md`, and updated `PagesController::STATUS_ROWS` and docs to reflect x86_64 + arm64 captures and `generate_writeup.rb`.

## 2026-07-29: moved container publishing to GitHub Actions #decision #milestone

replaced manual local Docker pushes with `.github/workflows/docker-publish.yml` building `linux/amd64` and `linux/arm64` manifests on `ghcr.io` (with `provenance: false` so GitHub Packages doesn't show `unknown/unknown` entries).

## 2026-07-14: fixed the returning "capture pending" hex-tile regression #incident #decision

noticed from the Actions tab that a capture run had succeeded days earlier, yet the live tiles still showed Fedora/Debian as "capture pending" and Ubuntu at "1,088 ms" (which came from the frozen May VMware sample table instead of real monthly C-Ray times of 359-456s).

the 2026-07-13 from-scratch rewrite had copied a pre-capture screenshot. gave `DistroBenchmark` a `#test(identifier)` lookup so `PagesController` reads C-Ray directly from each distro's parsed writeup instead of a hardcoded hash.

## 2026-07-13: fixed the hardcoded 24.04/41/12 distro version staleness bug #decision

live showcase tiles still said Ubuntu 24.04, Fedora 41, and Debian 12 while the actual writeups said 26.04, 44, and 13 because `distroMeta` hardcoded the release numbers. replaced it with `DistroBenchmark#version` parsing the `OS` spec line directly, and updated the hero SVGs and `social-card.svg` to match (leaving the frozen May 2026 VMware sample section alone).

## 2026-07-13: static-exported the Rails showcase to Vercel and fixed broken deploys #incident #decision

realized the Rails showcase is 100% static data just like the old Next.js `site/`, so i wrote `website/lib/tasks/export.rake` to boot the app in-process, render `/` and `/benchmarks/:distro`, scrape `/assets/`, and dump to `website/export/`. caught mojibake on em dashes right away because static servers don't send Rails' `charset=utf-8` header, fixed with `<meta charset="utf-8">` at the top of `<head>`.

checking Vercel showed every deploy had been silently failing since `site/` was deleted, and the first export deploy shipped unstyled because an unanchored `assets` rule in `.vercelignore` stripped `website/export/assets/` too :/ anchored it to `/assets`, overrode Vercel's build settings in `vercel.json`, and dropped `db:prepare` from CI since the app uses `--skip-active-record`.

## 2026-07-13: deleted website/ and rebuilt the Rails showcase from scratch #pivot #milestone

scrapped the old Devise CRUD + `/showcase` Rails app and rebuilt it showcase-only on Rails 8.0.5 / Ruby 4.0.5 with `--skip-active-record`, putting home and `/benchmarks/:distro` at root with no Bootstrap or Devise.

ported `lib/benchmarks.ts` to `DistroBenchmark`, kept `globals.css` styling and ERB SVG partials, and shrank the React theme toggle into a head init script plus 20 lines of vanilla `theme.js`.

## 2026-07-11: exposed arm64 captures on the showcase #milestone

the ARM64 VM had been capturing composites for a while without `/showcase` showing any of them. ran `generate_writeup.rb` on `*-arm64/composite-latest.xml` and added an optional `/:arch` route segment (`/showcase/ubuntu/arm64`) plus an x86/arm64 toggle. raw numbers aren't directly comparable (3 samples on ARM64 vs 8-15 on GitHub x86 runners), at least both are visible now.

## 2026-07-11: discovered the R pipeline never actually generated markdown writeups #decision #milestone

went to refresh the stale 2026-05 VMware writeups and found out `Parse_composite_*.R` only prints debug text and saves PNGs, nothing in the repo ever turned `composite.xml` into the markdown `parser.rb` reads!

wrote `benchmarks/generate_writeup.rb` to bridge `<System>`/`<Result>` XML nodes into markdown with matching mean/median/sample-stddev stats and ran it against all `composite-latest.xml` files.

## 2026-07-10: retired Next.js site/ and folded the showcase into Rails #decision #pivot #milestone

consolidated the two frontends by folding the static `site/` showcase into Rails under `/showcase`, porting `lib/benchmarks.ts` to `BenchmarkReport::Parser` and turning the SVG charts into ERB partials.

browser check caught `&middot;` printing literally because `<%=` escapes strings (swapped in the real Unicode middle dot), and fixed `fedora`/`debian` tiles that were still hardcoded to "capture pending".

## 2026-07-09: fixed a git-push race by splitting capture from publish jobs #pivot #decision

two back-to-back manual runs on the same day hit an add/add merge conflict on `benchmarks/fedora/captures/composite-2026-07-09.xml`. turned out `max-parallel: 1` on the x86 matrix was only there to stop matrix legs from racing each other's `git push`!

moved git commits out into dedicated `publish-x86` and `publish-arm64` jobs after the matrix finishes, letting the three x86 distros run concurrently and cutting a 90+ min sequential run down to ~23 min :D (kept `capture-ampere-arm64` sequential since those three containers share one VM).

## 2026-07-09: bumped distros to current releases and added arm64 fedora/debian #decision #milestone

moved x86 captures from ubuntu 24.04 / fedora 41 / debian 12 to ubuntu 26.04 / fedora 44 / debian 13, and turned the ARM64 leg into the same three-distro Docker matrix. hit two snags: `fedora:44` dropped `shtool` (automake/autoconf-archive/gettext-devel already cover aircrack-ng), and cold `ubuntu:26.04` pulls timed out at 90 min so i bumped the job limit to 150/180 min.

## 2026-07-06: arm64 CI died on a bad secret, not a dead VM #incident

monthly capture #25 died in ~45ms on "Set up SSH key" with zero output, way too fast to be a network timeout (those take ~5s). turned out the `OCI_AMPERE_SSH_KEY` secret was corrupted; re-pasting the key fixed auth immediately.

also found the ARM64 VM had lost PTS, R, and `/usr/local/bin/lbh-capture` since `cloud-init` doesn't rerun on existing instances, so i reprovisioned it over SSH to match `cloud-init.yml`.

## 2026-06-13: added Vitest coverage for site/ markdown parser #milestone

added Vitest with 10 tests around `lib/benchmarks.ts` (metadata, crafted fixture, empty guard, and real-corpus smoke test across all `benchmarks/<distro>/<distro>.md` files).

## 2026-06-13: rescued an unrunnable Rails test suite full of empty stubs #incident

Rails `test/` was nothing but empty scaffold stubs, and `bundle` had resolved `minitest 6.0.6` whose `Runnable#run` arity change crashes Rails 8.0.1 before any test runs :/ pinned `minitest "~> 5.25"` and wrote real model/mailer/controller tests.

caught two real bugs right away: `show` rendered `@performance_benchmark.data` (doesn't exist, every detail page 500'd, fixed to `results`), and `DashboardController#index` references a missing `score` column.

## 2026-06-12: Ruby 4.0 bundled-gem breakages and missing CSS watcher #incident

Rails stopped booting under Ruby 4.0.5 because `csv` moved from default gem to bundled gem (`LoadError`), added `gem "csv"` and `gem "tsort"` to the Gemfile.

then hit `Propshaft::MissingAssetError: application.css` because `bin/dev` had been stripped down to `rails server` without `dartsass:watch`. restored `Procfile.dev` + foreman-based `bin/dev`.

## 2026-05-31: wired up the arm64 capture pipeline end to end #milestone

got the full aarch64 cron pipeline running: parameterized `Parse_composite_Ubuntu.R` to handle both x86 and arm64 XML `<Scale>` units (fixing a 2024 bug where c-ray claimed "Milliseconds" instead of "Seconds"), added `capture-ampere-arm64` to `capture-benchmarks.yml`, set up a \$1/mo OCI budget alert (weird CLI quirk: `oci budgets budget budget create` with `budget` twice), and rebooted cleanly into kernel `6.17.0-1016-oracle`.

## 2026-05-31: first aarch64 capture and /home/ubuntu ownership quirk #milestone #incident

ran c-ray + tinymembench + aircrack-ng end-to-end on the Ampere A1 VM in ~25 min (c-ray 212.0s, memset 47,576 MB/s, aircrack-ng 4,154 k/s), then died on the final `mkdir` with `Permission denied`.

turns out OCI's Ubuntu cloud image ships `/home/ubuntu` owned by `root:root` because the dir exists before cloud-init creates the user. fixed with `chown` and patched `cloud-init.yml` to `chown ubuntu:ubuntu /home/ubuntu` as its first `runcmd` step.

## 2026-05-28: worked around cloud-init race and renamed package on Ampere VM #incident #decision

`cloud-init status --wait` failed twice on first boot: `write_files` raced ahead of `ubuntu` user creation (fixed with `defer: true`), and `libfreetype6-dev` was renamed to `libfreetype-dev` in Ubuntu 24.04. `runcmd` still installed PTS, R, and all 30 build deps fine, so i patched the two files over SSH without rebuilding.

## 2026-05-28: Ampere VM live in us-phoenix-1 #milestone

`tofu apply` worked on the second try post-PAYG (38s instance creation), kicking off background `cloud-init` for PTS, R, and `lbh-capture`.

## 2026-05-28: upgraded to Oracle PAYG to get past Free Tier VCN limits #decision #pivot

Free Tier accounts aren't allowed to file service-limit increase requests ("tenancy is not eligible"), blocking our 3rd VCN in `us-phoenix-1`. considered switching to `uk-london-1` or reusing another project's VCN, went with PAYG instead to keep everything in one region without cross-project coupling.

bonus surprise: upgrading auto-bumped Phoenix's VCN limit from 2 to 50 right away, and the 4-OCPU / 24-GB Ampere A1 shape stays \$0 under Always-Free caps.

## 2026-05-28: hit OCI's 2-VCN quota in us-phoenix-1 #incident #decision

`tofu apply` failed immediately with `400-LimitExceeded: vcn-count` because Always-Free caps at 2 VCNs per region and Phoenix already held `econos-vcn` and `ocaml-lob-vcn`. kicked off the quota-increase path above to keep network lifecycles separate.

## 2026-05-28: picked OpenTofu over Terraform for the OCI module #decision

HashiCorp dropped Terraform from Homebrew core after the BSL license change, so i went with OpenTofu (`tofu`): MIT license matches the repo, it reads standard `terraform { ... }` blocks, and `oracle/oci` publishes to both registries.

## 2026-05-28: brought back live VMs narrowly on Oracle Ampere arm64 #decision #pivot

GitHub Actions' free tier only gives x86_64 runners, leaving half the story missing. spun up an always-free Oracle Ampere A1 (4 OCPUs / 24 GB aarch64) driven strictly by the monthly cron rather than per-user-click VMs, giving us an arm64 column at \$0 without the Azure churn.

## 2026-05-23: kept noVNC submodule pinned for now #decision

left `website/noVNC/` pinned as a submodule even though live on-demand VMs were retired on 2026-05-20, since the Rails ingester still imports it and ripping it out cleanly is its own job.

## 2026-05-21: Fedora minimal container broke aircrack-ng builds #incident

chased three CI failures in one day before realizing `fedora:41` minimal ships without `which` (`which libtoolize` printed empty, `autogen.sh` silently kept going, and `make` built nothing), plus missing `gettext-devel`, `bison`, `flex`, and `autoconf-archive`.

## 2026-05-20: pivoted from per-click Azure VMs to monthly CI captures #pivot #decision

ripped out the old Azure VM-per-click + noVNC architecture and replaced it with monthly GitHub Actions container captures saved in git as `composite-YYYY-MM-DD.xml`. loses the live VNC watch view, gains reproducible data, \$0 cost, and zero public VNC ports or cleanup races.

## 2026-05-20: split the static showcase into a Next.js app on Vercel #decision

split off `site/` as a static Next.js export on Vercel so judges and recruiters have a clean showcase while the Rails app stays focused on ingestion and drill-downs.

## 2026-05-20: PTS batch-mode needs three layers to stay non-interactive #incident

dropping `<BatchMode><Configured>TRUE</Configured></BatchMode>` in XML wasn't enough, PTS kept prompting for its 7 yes/no questions until `batch-setup` flipped its own flag via piped stdin, and c-ray still needed `printf '1\n16\n'` piped in for resolution and rays-per-pixel :/

## 2026-05-18: revived the repo after a year-long pause #milestone

came back after sitting silent since June 2025, added the repo baseline, got Rails booting again, and parsed all three distro composites into writeups.

## 2025-06-15: "Trying to fix this" #incident

solo commit `41bb80c` with that exact message followed by six months of silence, likely where an Azure SDK change broke VM spinning. leaving a note so future-me knows why there's a gap.

## 2025-01-03: brought back Rails UJS for benchmark delete buttons #decision

Rails 8 dropped UJS by default, breaking `data-method="delete"` links on benchmark cards. added UJS back instead of rewriting every button into a Turbo form.

## 2025-01-01: added background jobs and VM status UI #milestone

hooked up background execution for PTS runs with live VM connection status and cleanup on completion (later retired on 2026-05-20, explains why `noVNC` is still in the repo).

## 2024-12-30: added live noVNC viewer for running VMs #milestone

wired up VNC + browser noVNC so users could watch Phoronix benchmarks run live inside the Azure VM.

## 2024-12-21: tied benchmark runs to per-distro Azure VMs #decision

built the original per-click flow: pick a distro -> spin up an Azure VM -> run PTS -> tear down. `linux_benchmarking.rb` at repo root is still left over from this era.
