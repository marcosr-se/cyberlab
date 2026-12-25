<!doctype html>
<title>Gift card</title>
<link rel="stylesheet" href="/style.css">
<?php
// The code of the card is not here: only its hash, so that nobody can read it.
$saved = "0e830400451993494058024219903391";
$code = $_GET["code"] ?? "";
if (md5($code) == $saved) {
    echo "<p>Thank you, Ruth! You have 50 euros.</p>";
} else {
    echo "<p>We do not know that card.</p>";
}
