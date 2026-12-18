#!/bin/sh
# Tomcat's writable folders (logs, temp, work, conf/Catalina) are links into /tmp,
# the only writable place on AWS Lambda. Create their targets, then start Tomcat.
set -e
mkdir -p /tmp/tomcat/logs /tmp/tomcat/temp /tmp/tomcat/work /tmp/tomcat/Catalina
exec catalina.sh run
