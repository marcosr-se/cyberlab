cd /home/student/audit || exit 1
# The program of the room lets a Monday go by: first the work of everybody, then what is still open
HOME=/home/student try-monday policy --judge 2>&1
