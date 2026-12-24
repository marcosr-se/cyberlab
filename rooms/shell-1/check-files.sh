h=/home/student
no() { echo "$1"; exit 1; }
[ -f $h/station.log ] && [ "$(wc -l < $h/station.log)" -eq 6000 ] || no "station.log has lost its lines. Press Reset, and do this question again on a new machine."
[ -f $h/welcome.txt ] || no "welcome.txt is not in your home any more. Move it back, and then copy it."
[ -d $h/report ] || no "There is no folder called report in your home."
[ -f $h/report/welcome.txt ] || no "There is no welcome.txt inside report."
cmp -s $h/welcome.txt $h/report/welcome.txt || no "The two files called welcome.txt are not the same."
[ -f $h/report/errors.txt ] || no "There is no errors.txt inside report."
grep ERROR $h/station.log | cmp -s - $h/report/errors.txt || no "errors.txt has $(wc -l < $h/report/errors.txt) lines, and they are not the right ones. It needs every line with ERROR, once, and nothing else. Make it again with >."
echo "The folder and its two files are right, and the originals are still there."
