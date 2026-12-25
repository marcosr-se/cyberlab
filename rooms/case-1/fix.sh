cd /home/student/queue
new=$(grep 'program of the copies moves' changes.csv | sed 's/.* to //')
sed -i.old "s|^    parent: .*|    parent: '$new'|" rule/packed.yml && rm -f rule/packed.yml.old
chown student:student rule/packed.yml
