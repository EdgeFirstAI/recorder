# SPDX-License-Identifier: Apache-2.0
# Copyright © 2026 Au-Zone Technologies. All Rights Reserved.

# Costmap Status Message Interface - edgefirst_msgs/msg/CostmapStatus
#
# EXPERIMENTAL: draft schema for testing the navigation prototype. Fields,
# constants and the CDR layout are likely to change, including breaking
# changes, until the schema is finalized.
#
# Published by the costmap service with each grid it publishes.
#
# Rules:
#   - header.stamp is the stamp of the source scan, not the publish time.
#   - header.frame_id is the frame the grid is expressed in.
#   - Counters count from the last reset and are monotonic until the next one.
#   - A consumer drops accumulated state when reset_stamp changes.
#   - Unknown scalars: NaN. Unknown enums: the *_UNKNOWN value (0).

std_msgs/Header header

# Time the service last reset its state.
builtin_interfaces/Time reset_stamp

# Scans turned into a grid.
uint32 scans_processed

# Scans passed over because a newer scan was waiting.
uint32 scans_skipped

# Scans missing from the input, counted from gaps in the scan stamps.
uint32 scans_dropped

# Scans whose class results missed the deadline and were used with class unknown.
uint32 class_misses

# Cells where the LiDAR saw free space and the camera saw an obstacle class.
uint32 conflicts

# State of this grid, as a bitmask of FLAG_* values.
uint32 FLAG_POSE_EXTRAPOLATED = 1  # Pose extrapolated from the last pose and twist
uint32 FLAG_SINGLE_SCAN       = 2  # Built from this scan alone, with no accumulation
uint32 FLAG_CLASS_MISS        = 4  # This scan was used with class unknown
uint32 FLAG_OBSTRUCTED        = 8  # Something near the sensor hides much of its view
uint32 flags

# Range in metres inside which the grid is trusted. NaN = unknown.
float32 trusted_range

# Source of the pose used to place scans in the grid.
uint8 POSE_SOURCE_UNKNOWN  = 0
uint8 POSE_SOURCE_ODOMETRY = 1  # The odometry service
uint8 POSE_SOURCE_EXTERNAL = 2  # The host's odometry or transforms
uint8 POSE_SOURCE_STATIC   = 3  # A fixed mount
uint8 POSE_SOURCE_NONE     = 4  # No pose: one scan at a time
uint8 pose_source

# Sensors whose evidence went into the grid.
uint8 SOURCE_UNKNOWN      = 0
uint8 SOURCE_LIDAR_CAMERA = 1
uint8 SOURCE_LIDAR        = 2
uint8 SOURCE_CAMERA       = 3
uint8 SOURCE_NONE         = 4
uint8 source_mode

# Health of each input, as one of the HEALTH_* values.
uint8 HEALTH_UNKNOWN = 0
uint8 HEALTH_OK      = 1
uint8 HEALTH_STALE   = 2  # Last input older than its deadline
uint8 HEALTH_MISSING = 3  # No input received since the last reset
uint8 lidar_health
uint8 camera_health
uint8 imu_health

================================================================================
MSG: std_msgs/Header
# Standard metadata for higher-level stamped data types.
# This is generally used to communicate timestamped data
# in a particular coordinate frame.

builtin_interfaces/Time stamp
string frame_id

================================================================================
MSG: builtin_interfaces/Time
# This message communicates ROS Time defined here:
# https://design.ros2.org/articles/clock_and_time.html

int32 sec
uint32 nanosec
