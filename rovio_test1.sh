#!/bin/bash

echo "=== Test 1: Recording 20s of static IMU+Camera data ==="

# Record IMU and camera topics
rosbag record -O test1_no_motion.bag /sc4/Imu /camera_image &
REC_PID=$!

# Wait 20 seconds for data collection
sleep 20

# Stop recording
echo "=== Stopping recording ==="
kill -INT $REC_PID
sleep 2

echo "=== Playing back dataset into ROVIO ==="

# Launch ROVIO with the existing rovio.info config
roslaunch rovio rovio_node.launch config:=/home/jetson/catkin_ws/src/rovio/cfg/rovio.info &
ROVIO_PID=$!

# Wait 5s so ROVIO is ready
sleep 5

# Play back the recorded dataset
rosbag play --clock test1_no_motion.bag

# Stop ROVIO after playback
echo "=== Stopping ROVIO ==="
kill -INT $ROVIO_PID
