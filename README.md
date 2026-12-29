# EdgeFirst MCAP Recorder

[![CI](https://github.com/EdgeFirstAI/recorder/actions/workflows/ci.yml/badge.svg)](https://github.com/EdgeFirstAI/recorder/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![EdgeFirst](https://img.shields.io/badge/EdgeFirst-Perception-green)](https://doc.edgefirst.ai/perception/)

**Record EdgeFirst Perception topics to MCAP files for analysis in Foxglove Studio**

EdgeFirst Recorder subscribes to Zenoh topics published by the EdgeFirst Perception stack and writes them to [MCAP](https://mcap.dev/) files with embedded ROS 2 message schemas. The resulting files can be opened directly in [Foxglove Studio](https://foxglove.dev/) for visualization, debugging, and data analysis.

## Features

- **Selective or Automatic Recording** - Specify individual topics or discover all active topics, including those that start publishing during the recording
- **JSON Topics** - Topics published as JSON text are recorded as schemaless JSON channels
- **Embedded Schemas** - ROS 2 message definitions are bundled at compile time for self-describing MCAP files
- **MCAP Compression** - Optional LZ4 or Zstd compression for smaller files
- **Radar Cube Rate Limiting** - Configurable FPS cap for high-bandwidth radar cube data
- **Storage Monitoring** - Automatic shutdown when disk space runs low
- **Duration Limits** - Optional time-bounded recording sessions, measured on the monotonic clock
- **Clock Step Markers** - Wall-clock steps (e.g. chrony correcting a device without a working RTC) are marked in the MCAP file instead of splitting it
- **Flexible Zenoh Configuration** - Peer/client modes, custom endpoints, multicast control

## Supported Topics

The recorder includes schemas for the following message types:

| Package | Messages |
|---------|----------|
| `edgefirst_msgs` | Box, CameraFrame, ControllerStatus, CostmapStatus, Date, Detect, LocalTime, Mask, Model, ModelInfo, PlannerStatus, RadarCube, RadarInfo, Tensor, TensorPlane, TensorStamped, Track, Vibration |
| `sensor_msgs` | BatteryState, CameraInfo, CompressedImage, FluidPressure, Image, Imu, MagneticField, NavSatFix, NavSatStatus, PointCloud2, RelativeHumidity, Temperature, TimeReference |
| `geometry_msgs` | AccelStamped, AccelWithCovarianceStamped, InertiaStamped, PointStamped, PolygonStamped, PoseArray, PoseStamped, PoseWithCovarianceStamped, QuaternionStamped, TransformStamped, Twist, TwistStamped, TwistWithCovarianceStamped, Vector3Stamped, WrenchStamped |
| `nav_msgs` | GridCells, MapMetaData, OccupancyGrid, Odometry, Path |
| `mavros_msgs` | Altitude, EstimatorStatus, ExtendedState, GPSRAW, State, StatusText, SysStatus, TimesyncStatus, VfrHud |
| `foxglove_msgs` | CompressedImage, CompressedVideo, ImageAnnotations |
| `std_msgs` | Bool, UInt8 |
| `visualization_msgs` | Marker |

A topic whose Zenoh encoding is `application/json` or `text/json` is recorded as JSON text without a schema.

## Quick Start

### Prerequisites

- Rust toolchain 1.88+ (pinned via `rust-version` in `Cargo.toml`)
- Running EdgeFirst Perception stack (or any Zenoh publisher)

### Installation

**From Source:**

```bash
git clone https://github.com/EdgeFirstAI/recorder.git
cd recorder
cargo build --release
sudo cp target/release/edgefirst-recorder /usr/local/bin/
```

**Cross-Compile for ARM64:**

```bash
cargo install cargo-zigbuild
cargo zigbuild --release --locked --target aarch64-unknown-linux-gnu.2.17
```

### Basic Usage

**Record all active topics (default):**

```bash
edgefirst-recorder
```

**Record specific topics:**

```bash
edgefirst-recorder camera/h264 radar/targets model/output
```

**Record for 30 seconds with Zstd compression:**

```bash
edgefirst-recorder --duration 30 --compression zstd
```

**Limit radar cube recording to 5 FPS:**

```bash
edgefirst-recorder --cube-fps 5
```

**Save to a specific directory:**

```bash
STORAGE=/data/recordings edgefirst-recorder
```

### Viewing Recordings

Open the generated `.mcap` file in [Foxglove Studio](https://foxglove.dev/):

1. Launch Foxglove Studio
2. Open the MCAP file from the file menu
3. Add panels for the recorded topics (image, point cloud, plot, etc.)

## CLI Reference

| Option | Env Var | Default | Description |
|--------|---------|---------|-------------|
| `<TOPICS>` | `TOPICS` | (all) | Space-delimited topics to record; empty = all active topics |
| `-d, --duration` | `DURATION` | | Recording duration in seconds (empty = unlimited) |
| `-t, --timeout` | | `5` | Topic discovery timeout in seconds |
| `-z, --compression` | `COMPRESSION` | `none` | Compression: `none`, `lz4`, `zstd` |
| `--cube-fps` | `CUBE_FPS` | | Radar cube FPS limit (`MAX` for native rate) |
| `--mode` | `MODE` | `peer` | Zenoh mode: `peer`, `client`, `router` |
| `--connect` | `CONNECT` | | Zenoh endpoints to connect to |
| `--listen` | `LISTEN` | | Zenoh endpoints to listen on |
| `--strip-hostname` | `STRIP_HOSTNAME` | | Has no effect: topics are always stored without the hostname |
| `--no-multicast-scouting` | `NO_MULTICAST_SCOUTING` | | Disable Zenoh multicast discovery |

The recorder shares the device hostname as its Zenoh session namespace, so topic arguments are bare application keys (`camera/h264`, `radar/cube`). A leading `/` is stripped. On the wire those keys appear as `{hostname}/camera/h264`. When no topics are given, discovery records every key in that namespace, and a key that first appears during the recording is added from its first sample. With an explicit topic list, only the listed topics that publish during the discovery timeout are recorded.

## Output

Recordings are saved as `<hostname>_<timestamp>.mcap` in the current directory, or in the directory specified by the `STORAGE` environment variable. The filename format is:

```
maivin_2025_06_15_14_30_00.mcap
```

Each file contains a `clock_sync` MCAP Metadata record describing the time synchronization state when it was opened (chrony tracking or kernel `adjtimex` state). When the wall clock is stepped during a recording, the recorder keeps writing the same file, adds a `clock_step` Metadata record per step, and shows the step on the Foxglove timeline through a `/clock_step` JSON topic. See [ARCHITECTURE.md](ARCHITECTURE.md#clock-steps) for the record layout.

Each file also contains a `recording_host` MCAP Metadata record with the hostname of the system that made the recording. See [ARCHITECTURE.md](ARCHITECTURE.md#recording-host) for the record layout.

## EdgeFirst Ecosystem

EdgeFirst Recorder is part of the [EdgeFirst Perception Middleware](https://doc.edgefirst.ai/perception/), capturing sensor and inference data for offline analysis.

- **[EdgeFirst Perception](https://doc.edgefirst.ai/perception/)** - Multi-sensor fusion middleware
- **[EdgeFirst Studio](https://edgefirst.studio)** - MLOps platform for edge AI
- **[EdgeFirst Modules](https://www.edgefirst.ai/edgefirstmodules)** - Maivin and Raivin hardware platforms

## Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) - Software architecture and design
- [TESTING.md](TESTING.md) - Testing and verification workflow
- [CHANGELOG.md](CHANGELOG.md) - Version history
- [CONTRIBUTING.md](CONTRIBUTING.md) - Contribution guidelines

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE) for details.

Copyright (c) 2025 Au-Zone Technologies. All Rights Reserved.

<img referrerpolicy="no-referrer" src="https://px.edgefirst.ai/a.png?x-pxid=d4474b6d-365c-4426-8058-6a8089ffa44d" alt="" width="1" height="1" style="position:absolute; width:1px; height:1px; opacity:0; pointer-events:none;" />
