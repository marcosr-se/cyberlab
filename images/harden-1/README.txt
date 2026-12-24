What this server has to do

  website   port 80     the shop window: it has to be open to everybody
  stock     port 5432   says how many lamps are left. Only the website asks it
  ssh       port 22     for the people who work here
  tasks     no port     makes a copy of the stock every two minutes

Who works here

  Ada       account ada, password tide-4481
            When the website hangs, she types:  sudo station restart website
            She does nothing else as root.

Nobody else has to log in. You have the tab root@target.
