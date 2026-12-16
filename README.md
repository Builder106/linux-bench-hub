# LinuxBenchHub

[![CI](https://github.com/Builder106/linux-bench-hub/actions/workflows/ci.yml/badge.svg)](https://github.com/Builder106/linux-bench-hub/actions/workflows/ci.yml)

LinuxBenchHub runs the same Phoronix benchmarks in Ubuntu, Fedora, and Debian containers on x86-64 and ARM64. The site shows CPU and memory measurements alongside the hardware and software recorded for each run. Compare distributions within a platform and use the platform details when reading results across machines.

[Browse benchmark results](https://linuxbenchhub.vercel.app/) · [Raw captures and write-ups](benchmarks/)

## From capture to site

The monthly workflow runs both architecture matrices, then publishes the available captures. Rails reads the captures for both platforms and can export the comparison pages as static HTML.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/architecture-dark.png">
  <img src="assets/architecture.png" alt="The monthly workflow runs x86-64 containers on GitHub Actions and ARM64 containers on an Ampere host. Published XML is read by Rails for static export." width="848">
</picture>

[Edit the diagram](assets/architecture.html).

The [capture workflow](.github/workflows/capture-benchmarks.yml) runs on the first day of each month and supports manual dispatch. The [ARM64 host guide](infra/oci-ampere/README.md) covers provisioning. The [website guide](website/README.md) covers serving and exporting the Rails app.

## Work with the data

The workflow saves Phoronix XML and telemetry JSON under `benchmarks/`. The Ruby write-up generator is a separate command that regenerates the x86 Markdown reports from the latest XML.

```bash
ruby benchmarks/generate_writeup.rb
```

- Use [`bin/lbh-compare-kernels`](docs/specs/kernel_comparison.md) to compare runs with matching recorded hardware and userland. The guide covers the regression threshold and exit codes.
- Use [`bin/lbh-export-trace`](docs/specs/trace_export.md) to export separately recorded `perf script` call stacks for Perfetto or FlameGraph.

## License

The project code uses the [MIT License](LICENSE). Phoronix Test Suite is separately licensed under GPLv3.
