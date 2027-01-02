#!/usr/bin/env bash
# Shared by every distro/architecture. Requires Ruby, PTS, PHP XML, and build deps.
set -euo pipefail

scripts_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output_dir=${1:?usage: run-workloads.sh OUTPUT_DIRECTORY}
run_root=$(mktemp -d "${TMPDIR:-/tmp}/lbh-workloads.XXXXXXXX")
trap 'rm -rf -- "$run_root"' EXIT

# PTS uses this root for config, suites, installed tests, and saved results.
# Fresh storage prevents partial or stale results from satisfying validation.
export PTS_USER_PATH_OVERRIDE="$run_root/"
export TEST_RESULTS_NAME=lbh-workloads
export FORCE_TIMES_TO_RUN=3
mkdir -p "$run_root/test-suites/local/lbh-workloads"
cp "$scripts_dir/pts-batch-config.xml" "$run_root/user-config.xml"
cp "$scripts_dir/workload-suite.xml" "$run_root/test-suites/local/lbh-workloads/suite-definition.xml"
# Non-root PTS defaults can still expand to the real home directory even
# with PTS_USER_PATH_OVERRIDE. Set absolute paths for both execution modes.
mkdir -p "$run_root/installed-tests"
export PTS_TEST_INSTALL_ROOT_PATH="$run_root/installed-tests/"
# shellcheck disable=SC2016 # PHP variables must reach PHP without shell expansion.
php -r '
  $xml = simplexml_load_file($argv[1]);
  $xml->Options->Installation->EnvironmentDirectory = $argv[2] . "/installed-tests/";
  $xml->Options->Testing->ResultsDirectory = $argv[2] . "/test-results/";
  if ($xml->asXML($argv[1]) === false) { exit(1); }
' "$run_root/user-config.xml" "$run_root"

# download.aircrack-ng.org answers CI runners with a 403 or a non-tarball
# page, so pts/aircrack-ng never installs. Seed PTS's download cache with the
# identical release tarball from GitHub. The checksum below is the one PTS
# itself pins for aircrack-ng-1.7.tar.gz, so a bad mirror download is discarded.
# PTS only reads the cache at PTS_DOWNLOAD_CACHE, not PTS_USER_PATH_OVERRIDE.
aircrack_sha256=05a704e3c8f7792a17315080a21214a4448fd2452c1b0dd5226a3a55f90b58c3
aircrack_tarball="$run_root/download-cache/aircrack-ng-1.7.tar.gz"
mkdir -p "$run_root/download-cache"
export PTS_DOWNLOAD_CACHE="$run_root/download-cache/"
if curl -fsSL --retry 3 --max-time 120 \
    -o "$aircrack_tarball" https://github.com/aircrack-ng/aircrack-ng/archive/refs/tags/1.7.tar.gz \
  && echo "$aircrack_sha256  $aircrack_tarball" | sha256sum -c --status -; then
  echo "Seeded download cache with aircrack-ng-1.7.tar.gz"
else
  rm -f -- "$aircrack_tarball"
  echo "warning: could not seed aircrack-ng-1.7.tar.gz; PTS will try upstream" >&2
fi

printf 'y\nn\nn\nn\nn\nn\nn\n' | phoronix-test-suite batch-setup
# All options are in the suite; stdin is closed so new prompts cannot hang CI.
ruby "$scripts_dir/../../bin/lbh-telemetry" --json --output "$run_root/telemetry.json" \
  --exec 'timeout 120m phoronix-test-suite batch-benchmark local/lbh-workloads' </dev/null

composite="$run_root/test-results/$TEST_RESULTS_NAME/composite.xml"
php "$scripts_dir/validate-workloads.php" "$composite"

# Publish only the validated result, atomically on the destination filesystem.
mkdir -p "$output_dir"
staged=$(mktemp "$output_dir/.composite.XXXXXXXX")
staged_telemetry=$(mktemp "$output_dir/.telemetry.XXXXXXXX")
trap 'rm -rf -- "$run_root"; rm -f -- "$staged" "$staged_telemetry"' EXIT
cp "$composite" "$staged"
chmod 644 "$staged"
cp "$run_root/telemetry.json" "$staged_telemetry"
chmod 644 "$staged_telemetry"
mv -f -- "$staged_telemetry" "$output_dir/telemetry.json"
mv -f -- "$staged" "$output_dir/composite.xml"
echo "Saved $output_dir/composite.xml"
