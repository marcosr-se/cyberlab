# As the student: the accounts that can log in now, against the people who work here
D=/home/student/office/.directory
open() { grep '"True"' "$1" | cut -d'"' -f2; }   # not with commas: an OU has them inside
now=$(open $D/users.csv); first=$(open $D/start/users.csv); gone=$(tr -d '"\r' < $D/start/left.csv | awk -F, 'NR > 1 {print $1}')
[ -n "$now" ] || { echo "Nobody can log in any more. Enable-ADAccount opens an account again."; exit 1; }
still=$(echo "$now" | grep -cxF "$gone")
[ "$still" = 0 ] || { [ "$still" = 1 ] && echo "There is still one person of left.csv who can log in." || echo "There are still $still people of left.csv who can log in."; exit 1; }
lost=$(echo "$first" | grep -vxF "$gone" | grep -vxF "$now" | head -1)
[ -z "$lost" ] || { echo "$lost is not in left.csv, and cannot log in any more. Enable-ADAccount opens an account again."; exit 1; }
more=$(echo "$now" | grep -vxF "$first" | head -1)
[ -z "$more" ] || { echo "The account of $more was closed on the first day, and now it is open. Close it again."; exit 1; }
echo "Whoever has left cannot log in, and everybody else is working."
