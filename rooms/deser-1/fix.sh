set -e
perl -0pi -e '
s/(ObjectInputStream in = new ObjectInputStream\(new ByteArrayInputStream\(file\)\);\n)/$1        in.setObjectInputFilter(ObjectInputFilter.Config.createFilter("Order;!*"));\n/;
s/(static Order read\(byte\[\] file\) throws Exception \{\n)/$1        String text = new String(file).strip();\n        if (text.matches("[a-z]+;[0-9]{1,3}")) {\n            String[] part = text.split(";");\n            return check(part[0], Integer.parseInt(part[1]));\n        }\n/;
s/return \(Order\) thing;/Order old = (Order) thing;\n        return check(old.what, old.number);/;
s/(    \/\*\* From an order to the bytes of a file\. \*\/)/    static Order check(String what, int number) throws IOException {\n        if (!prices.containsKey(what) || number < 1 || number > 50) throw new IOException("we cannot do that order");\n        return new Order(what, number, prices.get(what));\n    }\n\n$1/;
s/static byte\[\] write\(Order order\) throws IOException \{.*?\n    \}/static byte[] write(Order order) {\n        return (order.what + ";" + order.number + "\\n").getBytes();\n    }/s;
' /srv/site/App.java
restart-site
