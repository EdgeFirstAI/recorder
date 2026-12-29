# Changelog

All notable changes to EdgeFirst Recorder will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `recording_host` MCAP Metadata record written when each file is opened, with the recording system's `hostname` and the `topic_prefix` its topics are stored with, which is empty.
- Bundled schema for `edgefirst_msgs/ControllerStatus`, so the navigation controller's `controller/status` topic is recorded.
- Bundled schemas for `edgefirst_msgs/CostmapStatus` and `edgefirst_msgs/PlannerStatus`, with the `edgefirst_msgs/Reason` and `edgefirst_msgs/Target` definitions they hold, so the navigation services' `costmap/status` and `planner/status` topics are recorded. Without them the recorder skipped both topics. The definitions are those of the layout that carries reasons: both topics from services that publish the earlier layout are recorded under these definitions and cannot be decoded with them, so the navigation services have to be updated to that layout together with the recorder.
- Topics published as JSON text (Zenoh encoding `application/json` or `text/json`) are recorded on a channel with the `json` message encoding and no schema. They were skipped before.
- Bundled schemas for `geometry_msgs/Twist`, `std_msgs/Bool` and `std_msgs/UInt8`, so unstamped velocity commands and stop and enable signals are recorded.
- When recording all topics, a topic that starts publishing after the recording has begun is added to the file from its first sample, for up to 256 such topics. Only the topics active during discovery were recorded before.

### Changed

- `--strip-hostname` (`STRIP_HOSTNAME`) is still accepted but has no effect, and logs a warning when it is set. Topics are already stored without the hostname, and the option removed the first segment of the topic itself: `camera/h264` was stored as `/h264`.

## [1.11.0] - 2026-09-29

### Added

- `clock_sync` MCAP Metadata record written when each file is opened, with the chrony tracking state (`chronyc -c -n tracking`) or the kernel `adjtimex` state, `open_realtime_ns`, and `boot_epoch_ns` (EDGEAI-1944).
- Wall-clock step detection with a `timerfd` (`TFD_TIMER_CANCEL_ON_SET`). Each step larger than 1 s is logged and written as a `clock_step` MCAP Metadata record (`log_time_before`, `log_time_after`, `step_ns`, `monotonic_ns`, `detection`) in the same file (EDGEAI-1944).
- `/clock_step` JSON topic carrying each clock step for display on the Foxglove timeline (EDGEAI-1944).
- Once-per-topic warning when `publish_time` differs from `log_time` by more than 10 s; the values are still recorded unchanged (EDGEAI-1944).

### Changed

- Updated all dependencies to their latest releases, including `mcap` 0.25 (default chunk size 1 MiB, header library `mcap-rust/<version>`) and `zenoh` 1.10.1 (EDGEAI-1944).
- Minimum supported Rust version raised from 1.75 to 1.88, as required by the updated dependency tree (EDGEAI-1944).
- CI moved to the shared tiered workflows in `EdgeFirstAI/.github` v2.0.0: `ci.yml` (Quick, Full, `ci-gate`), `nightly.yml`, and the release chain `release.yml` (build on `release/X.Y.Z`), `tag-release.yml` (tag on release PR merge) and `publish.yml` (GitHub Release on tag). The previous `build.yml`, `test.yml`, `sbom.yml` and tag-triggered release, and the local SBOM and license scripts, are removed. Releases are no longer tagged by hand.
- Added `rust-toolchain.toml`, `.github/CODEOWNERS`, `.github/dependabot.yml` and `.github/copilot-instructions.md`.

### Fixed

- `--duration` is measured on the monotonic clock, so a wall-clock step no longer ends a recording early or extends it, and it now also stops a recording whose topics have gone silent (EDGEAI-1944).
- The recorder no longer panics when the system clock is set before the UNIX epoch (EDGEAI-1944).

## [1.10.1] - 2026-09-07

Patch release for EDGEAI-1094. Argument parsing only; no wire-format or
configuration-key changes from 1.10.0.

### Fixed

- Empty environment variables in `/etc/default/recorder` (`KEY=""`, e.g.
  `CUBE_FPS=""` or `TOPICS=""`) are now removed from the environment before
  argument parsing so clap applies the documented default instead of seeing a
  present-but-empty value (EDGEAI-1094). `#[tokio::main]` was replaced by an
  explicit runtime build so the scrub runs before any thread exists.

## [1.10.0] - 2026-09-03

### Added

- Embedded schema bundles for `nav_msgs/{GridCells,MapMetaData,OccupancyGrid,Path}`,
  `sensor_msgs/{RelativeHumidity,TimeReference}`, and
  `edgefirst_msgs/{Tensor,TensorPlane,TensorStamped}` so current MCAP
  recordings can preserve the newer ROS type definitions these topics use
  (EDGEAI-1389).

### Changed

- Updated the embedded `edgefirst_msgs/CameraFrame` schema bundle to the
  4.0-era tensor-backed layout while preserving the recorder's static-schema
  workflow (EDGEAI-1389).
- Refreshed the documented supported-schema inventory and ARM64 cross-compile
  instructions in `README.md` to match the recorder's current release process
  and embedded message set (EDGEAI-1389).

### Removed

- Dropped embedded `edgefirst_msgs/{CameraPlane,DmaBuffer}` schema bundles.
  EdgeFirst Schemas 4.0.0 removed those types; `CameraFrame` now carries a
  Tensor payload instead (EDGEAI-1389).

## [1.9.1] - 2026-08-31

### Fixed

- Raise unit-test coverage of empty-env parsing and hostname Zenoh namespace
  helpers so SonarCloud's Coverage on New Code quality gate passes on `main`
  (blocked the v1.9.0 GitHub Release)
- Release workflow waits only on build and SBOM checks instead of every CI
  check, so a SonarCloud quality-gate failure cannot block publishing binaries

## [1.9.0] - 2026-08-31

### Fixed

- Handle empty-string environment variables in `recorder.default` (e.g. `DURATION=""`, `TOPICS=""`, `CONNECT=""`, `LISTEN=""`) so systemd EnvironmentFile defaults do not crash startup

### Changed

- Set the Zenoh session namespace to the system hostname so discovered and
  explicit topics are bare application keys (`camera/h264`). Wire keys are
  `{hostname}/camera/h264` (EDGEAI-1396).
- **Breaking:** Removed `--all-topics` (`-a`); omitting topics now discovers and records all active Zenoh topics by default

## [1.8.0] - 2026-04-30

### Added

- **37 new schema definitions** bringing the total to 53 supported ROS 2
  message types for MCAP recording with full sub-message inlining:
  - `geometry_msgs`: PointStamped, Vector3Stamped, QuaternionStamped,
    PoseStamped, WrenchStamped, AccelStamped, InertiaStamped,
    PoseWithCovarianceStamped, TwistWithCovarianceStamped,
    AccelWithCovarianceStamped, PolygonStamped, PoseArray,
    TwistStamped, TransformStamped
  - `mavros_msgs`: Altitude, VfrHud, EstimatorStatus, ExtendedState,
    SysStatus, State, StatusText, GPSRAW, TimesyncStatus
  - `sensor_msgs`: BatteryState, FluidPressure, MagneticField, Temperature
  - `nav_msgs`: Odometry
  - `edgefirst_msgs`: Box, CameraFrame, CameraPlane, Date, Track, Vibration
  - `foxglove_msgs`: CompressedImage, CompressedVideo (fixed missing Time)
- `--strip-hostname` CLI flag / `STRIP_HOSTNAME` env var to optionally
  strip the hostname prefix from MCAP topic names (EDGEAI-1236).
- MCAP `publish_time` is now taken from the Zenoh sample timestamp when the
  publisher source-stamps messages, with a documented fallback to the
  recorder-side receive time. The recorder logs which mode each topic is
  using on its first sample (EDGEAI-1236).
- Schema registry round-trip test (`every_schema_key_matches_ros2_layout`)
  fails `cargo test` if any embedded `.msg` file is placed outside the
  canonical `schemas/<pkg>/msg/<Name>.msg` layout (EDGEAI-1236).
- `ARCHITECTURE.md` now documents the schema-addition workflow and the
  recorder's time model.

### Changed

- **Topic convention**: replaced `rt/` prefix with hostname-based topic
  convention. Topics are now recorded as-is (e.g. `/adis-uav1/flight/imu`).
  The old `rt/` prefix from zenoh-plugin-ros2dds is no longer added
  (EDGEAI-1236).
- Bumped dependencies to current upstream versions: zenoh 1.4.0 → 1.9.0,
  mcap 0.18.0 → 0.24.0, clap 4.5 → 4.6, tokio 1.45 → 1.52, signal-hook
  0.3 → 0.4, plus minor bumps across the rest of the tree. Pinned MSRV
  at `rust-version = "1.75"` (EDGEAI-1236).
- Topic encodings are now kept in a `BTreeMap`, so MCAP channel IDs are
  deterministic across runs (EDGEAI-1236).
- SIGINT/SIGTERM handler is now two-strike: the second signal forces
  `exit(130)` rather than waiting on a potentially wedged topic thread
  (EDGEAI-1236).
- Writer growth-rate check uses `saturating_sub` and a single
  `Instant::now()` per iteration; duration-limit check also uses
  `saturating_sub` to survive NTP backward jumps (EDGEAI-1236).
- Rebranded `CONTRIBUTING.md` to "EdgeFirst Recorder"; fixed the
  non-existent `cargo test --coverage` invocation; aligned coverage
  guidance with what CI actually enforces (EDGEAI-1236).

### Fixed

- `visualization_msgs/Marker` was stored without the `msg/` path segment,
  so the runtime schema lookup never matched and the topic was silently
  dropped even though it was advertised as supported. Moved the file to
  `src/schemas/visualization_msgs/msg/Marker.msg` (EDGEAI-1236).
- `build.rs` now emits `cargo:rerun-if-changed=src/schemas`, so edits to
  existing `.msg` files trigger regeneration of `src/schemas.rs`
  (EDGEAI-1236).
- `recorder.default` CUBE_FPS comment now matches the implementation
  ("empty = native rate", not "empty = skip") (EDGEAI-1236).
- Dropped the incorrect `Cargo.lock` entry from `.gitignore`; this is a
  binary crate and the lockfile is committed (EDGEAI-1236).

## [1.7.1] - 2026-03-01

### Added

- Added STORAGE parameter to `recorder.default` with default of `$HOME/recordings`
- Added environment variable expansion in storage path (`$HOME` and `~/` are resolved)

## [1.7.0] - 2026-02-26

### Changed

- Shortened environment variable names to use explicit short forms (DURATION, COMPRESSION, TOPICS, CUBE_FPS, MODE, CONNECT, LISTEN, NO_MULTICAST_SCOUTING)

### Added

- Added complete `recorder.default` configuration file for systemd EnvironmentFile usage
- Added `recorder.default` as a release artifact in GitHub Releases

### Fixed

- Fixed release workflow race condition where CI check wait failed before sentinel jobs were registered

## [1.6.1] - 2026-02-16

### Fixed

- Replaced incorrect DeepView VisionPack Trial EULA with Apache License 2.0 text in LICENSE file
- Added missing SPDX license headers to build.rs and src/schemas.rs

## [1.6.0] - 2026-02-16

### Changed

- Refactored error handling to use anyhow consistently with descriptive context messages
- Merged duplicate stream recording functions into single `record_topic` with optional rate limiting
- Replaced unbounded message channel with bounded channel (capacity 64) for backpressure
- Removed nightly-only rustfmt options for stable toolchain compatibility
- Rewrote README.md with features, supported topics, CLI reference, and quick start guide
- Rewrote ARCHITECTURE.md with mermaid diagrams for threading, data flow, and shutdown
- Release workflow now reuses CI build artifacts instead of rebuilding

### Added

- Created TESTING.md with Foxglove Studio verification workflow
- Added unit tests for CLI argument parsing (parse_fps, cube_fps)

### Fixed

- Fixed topic prefix stripping bug where `topic.replace("rt", "")` could corrupt topic names containing "rt" (now uses `strip_prefix`)

### Removed

- Removed dead test file (src/test.rs) that was never compiled
- Removed legacy Bitbucket Pipelines configuration

## [1.5.0] - 2025-12-26

### Changed

- Migrated from Bitbucket to GitHub
- Updated license to Apache-2.0
- Updated CI/CD to use GitHub Actions with SPS v2.1.1 compliance
- Updated to use cargo-zigbuild for manylinux2014 compatibility

### Security

- Added security policy and vulnerability reporting process

## [1.4.1] - 2025-06-09

### Changed

- Updated dependencies to latest versions
- Improved storage space monitoring with 60-second buffer check

### Fixed

- Fixed storage space check to prevent device from running out of space (EDGEAI-646)
- Fixed process exit code to return 0 on successful completion

## [1.4.0] - 2025-05-14

### Added

- Added Model message schema for edgefirst_msgs
- Added cargo config.toml for build configuration

### Changed

- Updated Mask message schema with boxed field support

## [1.3.3] - 2025-05-10

### Changed

- Lowered default topic discovery timeout from 10 to 5 seconds
- Updated dependencies

## [1.3.2] - 2025-04-30

### Changed

- Dependency updates

## [1.3.1] - 2025-03-25

### Fixed

- Fixed radar cube FPS regulation to allow 0 as valid value (EDGEAI-511)
- Fixed cube FPS parameter validation with proper max value

### Changed

- Updated dependencies

## [1.3.0] - 2025-02-24

### Changed

- Upgraded to Zenoh 1.2 and MCAP 0.15
- Zenoh now only gossips on loopback interface for improved network behavior
- Major dependency cleanup and upgrades

## [1.2.5] - 2025-01-29

### Added

- Added sensor_msgs/msg/Image.msg schema

### Changed

- Updated Bitbucket Pipelines for compatibility

## [1.2.4] - 2024-10-01

### Added

- Added RadarInfo IDL schema

## [1.2.3] - 2024-08-31

### Added

- Added TransformStamped message schema (RVN-291)
- Added radar cube FPS regulation option (EDGEAI-250)

### Changed

- Environment variable option for compression configuration

## [1.2.2] - 2024-08-30

### Added

- Added segmentation Mask message schema

## [1.2.1] - 2024-08-22

### Changed

- Updated cube_fps parameter documentation

## [1.2.0] - 2024-08-12

### Added

- Added segmentation mask schema support

## [1.1.5] - 2024-06-24

### Added

- Added LocalTime schema
- Added CompressedImage (JPEG) schema for sensor_msgs

### Fixed

- Fixed systemd MCAP recovery issue
- Fixed sonarcloud warnings (MVN2-93)

### Changed

- Updated timestamp from UTC to local time
- Made topic selection asynchronous for improved performance (MVN2-293)
- Improved signal handling for unwanted signals

## [1.1.4] - 2024-05-10

### Changed

- Removed unneeded dependencies
- Refactored library to move shared code to maivin-publisher

## [1.1.3] - 2024-04-29

### Added

- Added get_detect_data function for Detect message parsing

## [1.1.2] - 2024-04-26

### Changed

- Updated edgefirst-schemas to 1.1

## [1.1.1] - 2024-04-25

### Added

- Added DmaBuffer message schema

## [1.1.0] - 2024-04-23

### Added

- Added compression parameter (defaults to none)
- Added marker schema
- Added CameraInfo schema
- Added RadarCube schema
- Added all-topics flag for automatic topic discovery

### Changed

- Refactored schemas to automatically embed all locally known schemas
- Updated async threading for better multi-topic handling
- Various memory optimizations using Vec::with_capacity()

### Fixed

- Fixed topic prefix handling in MCAP output

## [1.0.4] - 2024-03-06

### Changed

- Improved storage directory and filename handling
- Cleaned up logging to avoid quotes around topics and filenames
- Updated timeout conditions

## [1.0.3] - 2024-03-05

### Fixed

- Fixed topic parsing with proper delimiter handling
- Fixed environment variable issues with clap

## [1.0.2] - 2024-03-05

### Added

- Added better logging for users and debugging
- Added topic prefix checks

### Changed

- Allow CLAP parameters to be set from environment variables
- Use connect instead of endpoints for Zenoh connection list

## [1.0.1] - 2024-03-05

### Changed

- Updated cargo dependencies
- Added dynamic topic support

## [1.0.0] - 2024-02-29

### Added

- Initial stable release
- MCAP format recording support with Zenoh integration
- STORAGE environment variable for output directory configuration
- Configurable topic recording via command line and environment

### Fixed

- Fixed AWS S3 path typo
- Added proper directory creation with error checking
