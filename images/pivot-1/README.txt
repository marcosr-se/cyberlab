THE WEBSITE  (target)

It has two network cards:
  10.13.37.10   the street. Everybody can come here.
  10.13.38.10   the office. There is only one machine there: office, 10.13.38.20

Who comes in by SSH:
  ada      looks after this machine and after the one of the office.
  photos   the company that makes our photos. They leave them here, and that is all.

What the office offers:
  5432     the stock. The website asks for it.
  80       the panel, with the salaries. Only for Ada.
  22       SSH. Only for Ada.

What goes out of the office at night:
  the backup, at 01:00, to 192.0.2.50, port 443.

The services of this machine:  station list
The records of the bridge:     /var/log/bridge/
