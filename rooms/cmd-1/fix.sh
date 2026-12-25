set -e
perl -0pi -e '
s/new ProcessBuilder\("sh", "-c", "\.\/label " \+ name\)/new ProcessBuilder(".\/label", "--", name)/;
s/String lines = run\(new ProcessBuilder\("sh", "-c", "grep -i " \+ what \+ " stock\.csv"\)\);/StringBuilder lines = new StringBuilder();\n        for (String line : Files.readAllLines(Path.of("stock.csv")))\n            if (line.toLowerCase().contains(what.toLowerCase())) lines.append(line).append("\\n");/;
s/Web\.escape\(lines\)/Web.escape(lines.toString())/;
' /srv/site/App.java
! grep -q '"sh"' /srv/site/App.java
restart-site
