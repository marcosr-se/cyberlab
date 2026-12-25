f=/home/student/blog/site/wp-config.php; [ -s $f ] || { echo "wp-config.php is missing or empty. Press Reset."; exit 1; }
s=$(grep -vE '^ *(//|#)' $f | tr -d ' "' | tr -d "'")
grep -q 'define(DB_PASSWORD,an-invented-one);' <<< "$s" || { echo "The settings of the database have changed, and the blog would not start."; exit 1; }
last=$(grep -n 'wp-settings.php' $f | head -1 | cut -d: -f1)
has() { # NAME VALUE WHY
  n=$(grep -c "^define($1," <<< "$s"); [ "$n" -gt 0 ] || { echo "$1 is missing: $3"; exit 1; }
  [ "$n" = 1 ] || { echo "$1 is written $n times. The first one wins, so leave only one."; exit 1; }
  grep -q "^define($1,$2);" <<< "$s" || { echo "$1 has another value, or the line does not end in );  It should say: define( '$1', $4 );"; exit 1; }
  [ "$(grep -n "$1" $f | head -1 | cut -d: -f1)" -lt "$last" ] || { echo "$1 is below the last line, and there it comes too late. Write it above."; exit 1; }
}
has WP_DEBUG false "the visitors see the errors." false
has DISALLOW_FILE_EDIT true "the panel can still write programs." true
has WP_AUTO_UPDATE_CORE minor "the small updates do not go in by themselves." "'minor'"
m=$(ls -l $f | cut -c8-10); [ "$m" = "---" ] || { echo "Everybody on the machine can still read the file with the password: chmod 640."; exit 1; }
echo "The errors stay at home, the panel does not write programs, and only its owner reads the password."
