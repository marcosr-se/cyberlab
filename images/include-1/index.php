<!doctype html>
<title>Lantern Supplies</title>
<link rel="stylesheet" href="/style.css">
<p>Today the shop is <?php include "today.txt"; ?></p>
<?php
$page = $_GET["page"] ?? "hours.php";
include "pages/" . $page;
