#!/bin/bash
set -euo pipefail

BAG=test2_little_motion.bag
SHIFT=2.654   # <- adjust if needed

echo "=== Test 2: Record ~30s with SMALL, SLOW motion ==="
echo "Move: slow pans/tilts, small translations. No whipping."

# 1) Record
rosbag record -O "$BAG" /sc4/Imu /camera_image &
REC_PID=$!
sleep 30
echo "=== Stopping recording ==="
kill -INT "$REC_PID"
wait "$REC_PID" || true
echo "=== Recording done: $BAG ==="

# 2) Playback into ROVIO with shifting
echo "=== Playback into ROVIO (camera shift = $SHIFT s) ==="
trap 'kill -INT ${SHIFT_PID:-0} ${ROVIO_PID:-0} 2>/dev/null || true; rosparam clear /use_sim_time 2>/dev/null || true' EXIT

rosparam set use_sim_time true

# Start shifter (listens to /camera_image_unshifted, publishes /camera_image)
rosrun rovio cam_time_shift.py _shift:=$SHIFT _in:=/camera_image_unshifted _out:=/camera_image &
SHIFT_PID=$!

# Start ROVIO (uses your fixed rovio.info)
roslaunch rovio rovio_node.launch &
ROVIO_PID=$!

# Let nodes settle
sleep 3

# Play the bag, but REMAP the camera so shifter can pick it up
# IMU stays the same; camera goes to /camera_image_unshifted
rosbag play --clock "$BAG" /camera_image:=/camera_image_unshifted

echo "=== Playback finished. Shutting down ==="
kill -INT "$ROVIO_PID" 2>/dev/null || true
kill -INT "$SHIFT_PID" 2>/dev/null || true
sleep 1
rosparam clear /use_sim_time 2>/dev/null || true
trap - EXIT
echo "=== Done. ==="
