# The whole project is built apart, and tried with good visitors and with others
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; H=/home/student/shop
javac -nowarn -d "$D/out" $H/*.java /usr/local/lib/lab/Try.java 2> "$D/err" || { echo "It does not compile: $(head -3 "$D/err" | sed "s|.*/shop/||" | tr '\n' ' ')"; exit 1; }
java -XX:TieredStopAtLevel=1 -Dshop="$D/shop" -Dsrc=$H -cp "$D/out" Try values
