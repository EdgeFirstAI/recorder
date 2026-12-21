# SPDX-License-Identifier: Apache-2.0
# Copyright © 2026 Au-Zone Technologies. All Rights Reserved.

# Controller Status Message Interface - edgefirst_msgs/msg/ControllerStatus
#
# EXPERIMENTAL: draft schema for testing the navigation prototype. Fields,
# constants and the CDR layout are likely to change, including breaking
# changes, until the schema is finalized.
#
# Published by the controller service each control cycle.
#
# Rules:
#   - header.stamp is the time of the control cycle.
#   - header.frame_id is the frame of the robot's base; the twists are
#     expressed in it.
#   - Counters count from the last reset and are monotonic until the next one.
#   - A consumer drops accumulated state when reset_stamp changes.
#   - Unknown scalars: NaN. Unknown enums: the *_UNKNOWN value (0).
#   - A Reason with code 0 is no reason.

std_msgs/Header header

# Time the service last reset its state.
builtin_interfaces/Time reset_stamp

# Commands stopped by the guard.
uint32 stops

# Commands slowed by the guard.
uint32 slowdowns

# Times the robot stopped short to let a tracked obstacle pass.
uint32 waits

# Times the supervisor entered STATE_BLOCKED.
uint32 blocks

# What the service does with commands.
uint8 MODE_UNKNOWN = 0
uint8 MODE_WATCH   = 1  # Watches the command the robot executes and can only stop it
uint8 MODE_DRIVE   = 2  # Publishes the robot's commands
uint8 mode

# Supervisor state.
uint8 STATE_UNKNOWN   = 0
uint8 STATE_IDLE      = 1  # No goal, or not told to go
uint8 STATE_FOLLOWING = 2  # Driving along the published path
uint8 STATE_YIELDING  = 3  # Slowing or stopped short so a tracked obstacle passes
uint8 STATE_BLOCKED   = 4  # Stopped: held by the guard, no progress, or no path
uint8 STATE_ARRIVED   = 5  # Within the tolerance of the goal
uint8 STATE_PAUSED    = 6  # Another source owns the robot, or the robot is not in its automatic mode
uint8 STATE_HOLDING   = 7  # At the standoff from the target, until it moves
uint8 STATE_AT_PASSAGE = 8  # Stopped short of a passage until it opens
uint8 state

# Source whose command is being sent.
uint8 OWNER_NONE          = 0
uint8 OWNER_NAVIGATION    = 1  # The path follower
uint8 OWNER_FOLLOW        = 2  # A follow application's own commands
uint8 OWNER_TELEOP        = 3  # Remote driving
uint8 OWNER_OPERATOR_STOP = 4  # An operator's stop is held
uint8 owner

# Mode of the robot's motion controller.
uint8 ROBOT_MODE_UNKNOWN = 0
uint8 ROBOT_MODE_MANUAL  = 1  # Driven by its transmitter
uint8 ROBOT_MODE_AUTO    = 2  # Takes commands from the host
uint8 ROBOT_MODE_HOLD    = 3  # Decelerated to zero and held
uint8 ROBOT_MODE_ESTOP   = 4  # Emergency stop latched
uint8 robot_mode

# What the guard did with the latest command.
uint8 VERDICT_UNKNOWN = 0
uint8 VERDICT_ADMIT   = 1  # Passed unchanged
uint8 VERDICT_SLOWED  = 2  # Scaled down
uint8 VERDICT_STOPPED = 3  # Replaced by a stop
uint8 verdict

# Term that set speed_cap.
uint8 TERM_NONE        = 0
uint8 TERM_ROBOT_LIMIT = 1  # The motion controller's own limit
uint8 TERM_PLANNER     = 2  # The planner's speed_limit
uint8 TERM_CURVATURE   = 3
uint8 TERM_CLEARANCE   = 4
uint8 TERM_APPROACH    = 5  # Nearing the end of the path
uint8 TERM_GUARD       = 6  # The guard's free distance
uint8 TERM_TARGET      = 7  # The target's speed, near the standoff
uint8 TERM_SEEN_FLOOR  = 8  # Stopping within the part of the path on floor known to be free
uint8 TERM_PASSAGE     = 9  # Passing through a passage
uint8 speed_cap_term

# Speed in m/s the follower is held to. NaN = none.
float32 speed_cap

# Distance in metres the swept footprint is clear for. NaN = unknown.
float32 free_distance

# Distance in metres of the base from the path. NaN = no path.
float32 cross_track_error

# Distance in metres from the base to the goal. NaN = no goal.
float32 goal_distance

# Bearing in radians of the target's position from the way the base faces,
# positive to the left. NaN = no target.
float32 target_bearing

# Command asked for by the owner. NaN = none.
geometry_msgs/Twist requested

# Command sent to the robot. NaN = none.
geometry_msgs/Twist sent

# Motion the robot reports. NaN = unknown.
geometry_msgs/Twist measured

# Why the latest command was stopped or slowed, or why the state is not
# STATE_FOLLOWING. Code 0 when neither.
Reason reason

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
MSG: geometry_msgs/Twist
# This expresses velocity in free space broken into its linear and angular parts.

geometry_msgs/Vector3 linear
geometry_msgs/Vector3 angular

================================================================================
MSG: geometry_msgs/Vector3
# This represents a vector in free space.

float64 x
float64 y
float64 z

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
