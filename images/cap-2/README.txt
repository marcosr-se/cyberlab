FILES, the file server of Meridian. In the lab this machine is called target.

It answers   port 22                    to web and to logs, and to nobody else

It calls     10.13.37.30 (logs)         port 5514, the records, all day
                                        port 22, the copy of the night
             @UPDATES@   the updates    port 443
             @PRINTERS@   the printers   port 443, on Thursdays
Nothing else. If you need another call, write it here first.

WHO COMES IN, always with a key
  hugo                  looks after the three machines. He may do everything
  sync, photos, stock   three programs of the shop, from web

WHO DOES WHAT
  elena       works here, in the warehouse. She restarts the scheduled tasks when they get
              stuck, and that is all:   sudo /usr/local/sbin/station restart tasks
  nightly.sh  in /opt/meridian. Root runs it every night. It counts the files and makes the copy

WHAT WE KNOW, AND CANNOT CHANGE YET
  The three programs of the shop use sudo without limits (/etc/sudoers.d/shop). The company
  that made the shop says that it will repair it in December. Until then, leave it.
  The machine web is theirs too, with its passwords. We have asked for keys, in writing.
