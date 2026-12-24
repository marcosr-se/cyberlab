cd /home/student
mkdir report
cp welcome.txt report
grep ERROR station.log > report/errors.txt
chown -R student:student report
