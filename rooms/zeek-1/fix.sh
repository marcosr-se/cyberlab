sed -i.old 's/if max(gaps) - min(gaps) < 30:/if max(gaps) < 1.3 * average and min(gaps) > 0.7 * average and len(who[place]) < 4:/' /home/student/zeek/beacon.py
rm /home/student/zeek/beacon.py.old
