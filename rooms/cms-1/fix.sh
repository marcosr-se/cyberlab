cd /home/student/blog/site
for p in $(ls wp-content/plugins); do grep -qx "$p" ../switched-on.txt || rm -r wp-content/plugins/$p; done
sed "s/define( 'WP_DEBUG', true );/define( 'WP_DEBUG', false );/" wp-config.php | awk '/Write new lines/ { print "define( \047DISALLOW_FILE_EDIT\047, true );\ndefine( \047WP_AUTO_UPDATE_CORE\047, \047minor\047 );" } { print }' > ../new.php
cat ../new.php > wp-config.php; rm ../new.php; chmod 640 wp-config.php
