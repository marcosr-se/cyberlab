cd /home/student/shop
for f in chat.js stats.js map.js; do
  h=$(openssl dgst -sha256 -binary approved/$f | base64)
  sed "s|/$f\">|/$f\" integrity=\"sha256-$h\" crossorigin=\"anonymous\">|" pay.html > new.html; cat new.html > pay.html
done
sed "s|default-src \*|default-src 'self'; script-src 'self' https://cdn.brightwidgets.example; form-action 'self'|" pay.html > new.html; cat new.html > pay.html; rm new.html
sed 's/innerHTML/textContent/; s/^if (back) .*/if (back) {\n  const where = new URL(back, shop);\n  if (where.origin === shop) document.getElementById("back").href = where.href;\n}/' gift.js > new.js; cat new.js > gift.js
sed 's/^    const value = extra\[key\];/    if (key === "__proto__" || key === "constructor" || key === "prototype") continue;\n&/' prefs.js > new.js; cat new.js > prefs.js; rm new.js
