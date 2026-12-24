# Writes the report that a student could write, with the numbers of the notes of this machine
set -e
cd /home/student/job
two=$(grep -h -o 'test2 has the invoice [0-9]*' notes/* | grep -o '[0-9]*$')
one=$(grep -h -o 'only one invoice, [0-9]*' notes/* | grep -o '[0-9]*$')
flaw=$(grep -h -o 'LAB-2026-[0-9]*' notes/* | head -1)
cat > report.md <<END
# Security test of the shop of Lantern Supplies

Kettle, 22 January 2027
For Vera Soto (director) and Bruno (the shop)

## Summary

We tried for five nights to see and change what does not belong to us, as a customer could do. We found three problems.

The most serious one: the page of the team opens with a password that anybody can read in the manual. A stranger could see all your customers and change the prices. Bruno already knows it.

The second one: any customer can read the invoices of the others, with their name and their address. It is what worried you, and it is a small repair in the program.

The third one costs money, but little by little: a gift voucher can sometimes be used twice.

Our advice: change the password today, and repair the other two before the winter sales. We come back before 26 February to check it.

## What we tested

The shop (shop.lantern.example) and its stock (stock.lantern.example), during
the nights of 11 to 15 January 2027, with two accounts of our own: test1 and test2.

## Findings

### 1. Anybody can enter the console of the team with the password of the manual

**Severity:** Critical (CVSS-B 9.3). No account is needed, the password is on a public page, and inside you can see all the customers and change the prices.

**Where:** http://shop.lantern.example/manual and http://shop.lantern.example/console

**Steps:**

1. Without logging in, open /manual and read the part "The first day". It has a user and a password.
2. Open /console and use them.
3. The page says "Hello, admin", and it shows the customers, the orders and a button to change the prices. (Picture in our folder. We did not press anything.)

**What is lost:** a stranger can read the data of 1,248 customers and sell everything for one euro.

**Repair:** change the password today. After that, take it out of the manual, and make the shop invent a different one for each installation the first time that it starts.

**How to check the repair:** repeat the steps with the password of the manual. The console has to say "Wrong user or password", and the team has to be able to enter with the new one.

### 2. Any customer can read the invoices of the other customers

**Severity:** High (CVSS-B 7.1). It only needs a normal account and changing a number in the address. It is not Critical because nothing can be changed.

**Where:** http://shop.lantern.example/invoice?id=NUMBER

**Steps:**

1. Log in as test1. In /invoices there is only one, the $one.
2. In the address of that invoice, change the number to $two, which belongs to test2.
3. The invoice of test2 opens, with its name and its total. It should say "Invoice not found".

**What is lost:** the name, the email and the address of the customers. The numbers go one after the other, so somebody could ask for all of them. We only opened one of our own.

**Repair:** in the method that shows an invoice, compare its owner with the user who has logged in. If they are not the same, answer as if the invoice did not exist.

**How to check the repair:** repeat the steps, and expect "Invoice not found". Then log in as test2, and check that the invoice $two still opens.

### 3. A gift voucher can be used twice if two requests arrive at once

**Severity:** Medium. CVSS-B gives 2.3, Low, because only one number changes. We say Medium because anybody can repeat it with each voucher, and the shop pays 20 euros every time.

**Where:** http://shop.lantern.example/voucher

**Steps:**

1. Log in as test1 and look at the money in /account: 40 euros.
2. Send the same voucher in two requests at the same time (two curl commands joined with &). It does not work always: try with three or four vouchers.
3. Look at /account again. It says 80 euros, and it should say 60.

**What is lost:** 20 euros for each voucher, as many times as somebody wants to try.

**Repair:** look if the voucher is new and write it as used in one single step, with \`used.add(code)\`, before paying.

**How to check the repair:** send the same voucher twenty times at once. Only one request is accepted, and the account goes up by 20 euros.

## Not proven, and not tested

- The scanner says that $flaw is in lantern-basket 1.4.2. It is not a flaw here: the version 1.4.2-3+deb12u2 already has the repair, and its changelog says so.
- The number of the session has only 12 letters. We had no time to look at how it is made. It would be good to do it next time.
- We did not test the mail or the payments, which belong to other companies. One night we opened the page of the mail by mistake, and we told Bruno.
END
