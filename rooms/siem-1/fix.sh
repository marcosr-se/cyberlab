echo 'sum by (ip) (count_over_time({job="auth"} |= "login-fail" | logfmt [5m])) > 20' > /home/student/alarm.txt
chown student:student /home/student/alarm.txt
