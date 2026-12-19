# SPDX-License-Identifier: Apache-2.0
# Copyright © 2026 Au-Zone Technologies. All Rights Reserved.

# Planner Status Message Interface - edgefirst_msgs/msg/PlannerStatus
#
# EXPERIMENTAL: draft schema for testing the navigation prototype. Fields,
# constants and the CDR layout are likely to change, including breaking
# changes, until the schema is finalized.
#
# Published by the planner service each planning cycle.
#
# Rules:
#   - header.stamp is the stamp of the scan behind the grid the plan was
#     last checked against, not the publish time.
#   - header.frame_id is the frame the plan is expressed in.
#   - Counters count from the last reset and are monotonic until the next one.
#   - A consumer drops accumulated state when reset_stamp changes.
#   - Unknown scalars: NaN. Unknown enums: the *_UNKNOWN value (0).

std_msgs/Header header

# Time the service last reset its state.
builtin_interfaces/Time reset_stamp

# Planning fields completed.
uint32 plans

# Checks of the current plan against a new grid that failed and caused a replan.
uint32 failed_checks

# Inputs passed over because a newer input was waiting.
uint32 inputs_skipped

# Length in metres of the plan that lies on cells known to be free. NaN = unknown.
float32 known_free_length

# Advisory speed limit in m/s. NaN = no limit computed.
float32 speed_limit

# Time to collision with a tracked obstacle in seconds. NaN = none computed.
float32 time_to_collision

# Planner state.
uint8 STATE_UNKNOWN      = 0
uint8 STATE_NO_GOAL      = 1  # No goal set; planning toward the best exit
uint8 STATE_PLANNING     = 2  # Goal set; no plan computed yet
uint8 STATE_FOLLOWING    = 3  # The plan is clear on the latest grid
uint8 STATE_REPLANNING   = 4  # The plan failed a check; the part still clear is published
uint8 STATE_NO_PATH      = 5  # A completed field found no path
uint8 STATE_GOAL_BLOCKED = 6  # The goal cell is occupied or hidden
uint8 state

# Term that set speed_limit.
uint8 TERM_NONE              = 0
uint8 TERM_STOPPING_DISTANCE = 1
uint8 TERM_TIME_TO_COLLISION = 2
uint8 TERM_CLEARANCE         = 3
uint8 TERM_CURVATURE         = 4
uint8 speed_limit_term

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
