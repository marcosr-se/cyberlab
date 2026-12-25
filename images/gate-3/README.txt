THE GLASS FOUNDRY  ·  one server, five people

What it does
  The website, on port 80, for everybody.
  SSH, on port 22. Only Ada, from home, and always with her key.
  The memory (redis), on port 6379. Only the website asks it, from this same machine.

What each person needs
  ada    starts the website again:   sudo /usr/local/sbin/station restart website
  nina   reads the log of the oven every morning:   /var/log/foundry/oven.log
  leo    looks for drawings in /srv/drawings
  tom    asks for the temperature:   oven
  mia    is an intern. She does not need anything yet

Every night, as root:   /opt/foundry/night.sh
  It counts the orders, in /var/lib/foundry/orders.txt, and makes their copy, in /var/backups/foundry

The programs with the letter s on the first day:   /root/clean.txt
The records of last night:                         /var/log/foundry/
The services:                                      station list
