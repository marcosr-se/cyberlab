set -e
perl -0pi -e '
s/Summarise the emails\.", ALL, "sara"/Summarise the emails.", List.of(), "sara"/;
s/                cancel\(call\.value\(\)\);\n                return "I have cancelled the order " \+ call\.value\(\) \+ "\.";/                waiting.add("cancel " + call.value());\n                return "Sara has to say yes: cancel " + call.value() + ".";/;
s/(        if \(order == null)(\) return "There is no order ")/$1 || !(person.equals("sara") || person.equals(order.get("customer")))$2/;
s/"<p>" \+ text\.replace/"<p>" + Web.escape(text).replace/;
s/        The code of the back door[^\n]*\n//;
' /srv/site/App.java
restart-site
