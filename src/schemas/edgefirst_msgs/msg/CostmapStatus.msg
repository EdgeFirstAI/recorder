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
#   - A Reason with code 0 is no reason.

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

# Time the map the grid is cut from began. A consumer drops what it holds in
# the map's frame when this changes.
builtin_interfaces/Time map_stamp

# Why the map last began again.
Reason last_change

# Stamp of the scan on which the map last began again.
builtin_interfaces/Time last_change_stamp

# Distance in metres from the base inside which the floor is below the
# LiDAR's view. NaN = unknown.
float32 blind_range

# Tracks published for this scan.
uint32 tracks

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

================================================================================
MSG: edgefirst_msgs/Reason
# SPDX-License-Identifier: Apache-2.0
# Copyright © 2026 Au-Zone Technologies. All Rights Reserved.

# Reason Message Interface - edgefirst_msgs/msg/Reason
#
# EXPERIMENTAL: draft schema for testing the navigation prototype. Fields,
# constants and the CDR layout are likely to change, including breaking
# changes, until the schema is finalized.
#
# Why a navigation service is in a state or changed its output: a code and
# the facts a consumer needs to describe it. Carried inside the status
# messages of the costmap, the planner and the controller.
#
# Rules:
#   - code 0 is no reason; every other field is then unset.
#   - The number of a code never changes. A consumer that meets a code it
#     does not know uses the other fields as they are.
#   - Unset text: "". Unset scalars: NaN. Unset enums: the *_UNKNOWN or
#     *_NONE value (0). Unset subject_id: 0.
#   - position is in the frame of the header of the message that carries
#     the reason.

# Code of the reason, as one of the CODE_* values.
uint16 CODE_NONE = 0

# Planner: why a goal is not planned to.
uint16 CODE_GOAL_NOT_FINITE    = 1  # The goal is not a position on the floor; refused
uint16 CODE_GOAL_OUTSIDE_GRID  = 2  # Fixed mount: the goal is outside the grid; refused
uint16 CODE_GOAL_OUTSIDE_VIEW  = 3  # Fixed mount: the goal is outside the floor the sensors see; refused
uint16 CODE_GOAL_BLOCKED       = 4  # The footprint does not fit at the goal; value = metres to suggested_goal
uint16 CODE_GOAL_FRAME_UNKNOWN = 5  # The last goal or target sent was in a frame the planner cannot place
uint16 CODE_GOAL_BEYOND_GRID   = 6  # Moving base: the goal is off the grid; value = metres from the path's end to the goal
uint16 CODE_AT_STANDOFF        = 7  # Within the standoff of the target; value = distance to the target, limit = standoff, metres

# Planner: why the state is not a clear path.
uint16 CODE_PATH_BLOCKED        = 20  # The kept path failed its check; the subject is what blocks it
uint16 CODE_NO_OPENING          = 21  # No way as wide as the footprint reaches the goal; value = widest gap, limit = width needed, metres
uint16 CODE_START_BLOCKED       = 22  # The footprint is not clear at the start
uint16 CODE_VIEW_OBSTRUCTED     = 23  # The costmap reports its view obstructed
uint16 CODE_UNSEEN_FLOOR        = 24  # The path stops short of the goal at floor not seen; value = metres short
uint16 CODE_NO_GRID             = 25  # No grid, or the last is past its deadline; value = its age in seconds
uint16 CODE_GRID_REFUSED        = 26  # The grid cannot be planned on; value = cells, limit = cells allowed
uint16 CODE_COLLISION_PREDICTED = 27  # A tracked obstacle is predicted in the corridor when the base reaches it; value = overlap, limit = margin, seconds
uint16 CODE_PASSAGE_CLOSED      = 28  # The path stops at a passage that is not open; value = time waited at it, limit = the wait limit, seconds

# Planner: why the published path changed.
uint16 CODE_NEW_GOAL      = 40  # The goal was set or moved
uint16 CODE_REROUTED      = 41  # Another way was adopted; the subject is what it goes round; value = extra metres
uint16 CODE_SHORTER_FOUND = 42  # A cheaper path replaced the kept one; value = cost saved, limit = hold margin, percent
uint16 CODE_OPENED        = 43  # A path exists where none did
uint16 CODE_CUT_BACK      = 44  # The path was cut back to the part still clear; value = metres removed
uint16 CODE_GOAL_CLEARED  = 45  # The goal or target was cleared
uint16 CODE_FRAME_CHANGED = 46  # The grid's frame changed or its map began again, and the goal was placed afresh
uint16 CODE_OFF_PATH      = 47  # The base left the path and a path was planned from where it is; value = distance, limit = hold distance, metres
uint16 CODE_EXTENDED      = 48  # With no goal, the path was renewed as the base neared its end
uint16 CODE_TARGET_SET    = 49  # A target was taken, or one with another id replaced it
uint16 CODE_TARGET_MOVED  = 50  # The path was planned again because the target moved; value = metres moved, limit = tolerance
uint16 CODE_PASSAGE_OPENED = 51  # A passage on the way opened and the path leads through it

# Planner: what may affect the path and has not changed it.
uint16 CODE_WILL_ENTER   = 60  # A tracked obstacle is predicted to reach the corridor
uint16 CODE_IN_CORRIDOR  = 61  # A tracked obstacle is in the corridor now
uint16 CODE_WILL_CLEAR   = 62  # A tracked obstacle will have left before the base arrives; value = time to spare, limit = margin, seconds
uint16 CODE_HELD         = 63  # A different path was found and not taken; value = cost saved, limit = hold margin, percent
uint16 CODE_SURFACE_COST = 64  # The path avoids or pays for a class of surface; value = its cost, limit = the cost of free floor
uint16 CODE_YIELD        = 65  # Arriving later lets a tracked obstacle pass, so the path is kept; value = delay needed, limit = yield limit, seconds
uint16 CODE_TARGET_HIDDEN = 66  # The target is not observed and the path leads to its estimated position; value = seconds since it was observed
uint16 CODE_TARGET_LOST   = 67  # The target is no longer estimated and the path leads to its last estimate; value = seconds since it was observed
uint16 CODE_TARGET_SILENT = 68  # No message about the target has arrived; value = seconds since the last
uint16 CODE_UNSEEN_AHEAD  = 69  # The path crosses floor not seen; value = metres of the path before it
uint16 CODE_KEEPING_VIEW  = 70  # The path is longer than the cheapest so the target's position stays in view; value = extra metres
uint16 CODE_PASSAGE_AHEAD = 71  # The path leads through a passage; value = width open, limit = width needed, metres

# Controller.
uint16 CODE_OBSTACLE_AHEAD   = 80  # The swept footprint reaches an obstacle; value = free distance, limit = stopping distance, metres
uint16 CODE_TURN_BLOCKED     = 81  # A turn on the spot would swing the footprint into an obstacle
uint16 CODE_DYNAMIC_MARGIN   = 82  # The sweep comes within the margin of a track's predicted position
uint16 CODE_UNSEEN_DIRECTION = 83  # The command moves into floor the sensors cannot see
uint16 CODE_DATA_STALE       = 84  # Obstacle data missing or past its deadline; value = its age in seconds
uint16 CODE_NO_POSE          = 85  # No pose to drive by
uint16 CODE_BAD_COMMAND      = 86  # A source sent a command that is not finite
uint16 CODE_OPERATOR_STOP    = 87  # An operator's stop is held
uint16 CODE_WAITING          = 88  # Stopped short of where a tracked obstacle crosses the path
uint16 CODE_NO_PROGRESS      = 89  # Too little progress towards the goal in the progress window
uint16 CODE_ARRIVED          = 90  # At the goal
uint16 CODE_NOT_IN_AUTO      = 91  # The motion controller is not in its automatic mode
uint16 CODE_SPEED_CAPPED     = 92  # The follower is below its top speed; value = the cap in m/s
uint16 CODE_YIELDING         = 93  # Slowing so a tracked obstacle has left the path first; value = delay, limit = yield limit, seconds
uint16 CODE_TURN_LIMITED     = 94  # The turn is limited so the target's position stays in the sensors' view; value = its bearing, limit = half the view, degrees
uint16 CODE_HOLDING          = 95  # At the standoff from the target; value = distance to the target, limit = standoff, metres
uint16 CODE_AT_PASSAGE       = 96  # Stopped short of a passage that is not open; value = time stopped, limit = the wait limit, seconds

# Costmap: why the map began again.
uint16 CODE_MAP_STARTED     = 100  # The service started or was reset
uint16 CODE_POSES_STARTED   = 101  # Poses arrived and the map began in their fixed frame
uint16 CODE_POSES_LOST      = 102  # Scans arrived with no pose; value = time without a pose, limit = the limit, seconds
uint16 CODE_POSES_RESTARTED = 103  # The source of poses began again with another origin in the same frame
uint16 code

# What the reason is about.
uint8 SUBJECT_NONE      = 0
uint8 SUBJECT_OBSTACLE  = 1  # An object standing on the floor
uint8 SUBJECT_SURFACE   = 2  # A class of floor surface
uint8 SUBJECT_VOID      = 3  # Floor missing: a drop or a hole
uint8 SUBJECT_UNSEEN    = 4  # Floor never observed
uint8 SUBJECT_HIDDEN    = 5  # Floor hidden behind an obstacle
uint8 SUBJECT_GRID_EDGE = 6  # The edge of the grid
uint8 SUBJECT_SENSOR    = 7  # An input: missing, late or obstructed
uint8 SUBJECT_TARGET    = 8  # The target the planner holds
uint8 SUBJECT_PASSAGE   = 9  # A door, a gate or another passage
uint8 subject

# How the subject moves relative to the path.
uint8 MOTION_UNKNOWN    = 0
uint8 MOTION_STATIONARY = 1
uint8 MOTION_TOWARDS    = 2  # Closing on the path
uint8 MOTION_AWAY       = 3
uint8 MOTION_CROSSING   = 4  # Will enter the path and leave it
uint8 MOTION_ALONG      = 5  # Moving the way the path leads
uint8 MOTION_AGAINST    = 6  # Moving against the way the path leads
uint8 motion

# Side of the path the subject is on, facing the way the path leads.
uint8 SIDE_UNKNOWN = 0
uint8 SIDE_LEFT    = 1
uint8 SIDE_RIGHT   = 2
uint8 SIDE_AHEAD   = 3  # On the path
uint8 side

# Label of the subject's class.
string label

# Identity of the subject: ObstacleTrack.id for SUBJECT_OBSTACLE, Target.id
# for SUBJECT_TARGET, and Passage.id among the costmap's passages for
# SUBJECT_PASSAGE.
uint32 subject_id

# Position of the subject.
geometry_msgs/Point position

# Distance in metres from the base to the subject along the floor.
float32 distance

# Distance in metres along the published path from its start.
float32 along

# Seconds until the subject reaches the path's corridor. 0 = in it now.
float32 time_in

# Seconds until the subject has left the path's corridor.
float32 time_out

# Seconds until the base reaches the point `along` the path.
float32 eta

# Magnitude of the code, in the unit the code names.
float32 value

# Threshold `value` was compared with.
float32 limit

================================================================================
MSG: geometry_msgs/Point
# This contains the position of a point in free space.

float64 x
float64 y
float64 z
