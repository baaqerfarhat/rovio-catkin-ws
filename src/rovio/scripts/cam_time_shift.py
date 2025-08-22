#!/usr/bin/env python3
import rospy
from sensor_msgs.msg import Image
from std_msgs.msg import Header

def main():
    rospy.init_node('cam_time_shift')
    shift = float(rospy.get_param('~shift', 0.0))
    in_topic = rospy.get_param('~in', '/camera_image_unshifted')
    out_topic = rospy.get_param('~out', '/camera_image')

    pub = rospy.Publisher(out_topic, Image, queue_size=10)

    def cb(msg: Image):
        h = Header()
        h.seq = msg.header.seq
        h.frame_id = msg.header.frame_id
        h.stamp = msg.header.stamp + rospy.Duration.from_sec(shift)
        msg.header = h
        pub.publish(msg)

    rospy.Subscriber(in_topic, Image, cb, queue_size=50)
    rospy.loginfo(f"cam_time_shift: shifting {shift:.3f}s  {in_topic} -> {out_topic}")
    rospy.spin()

if __name__ == '__main__':
    main()
