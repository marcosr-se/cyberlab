<?php
// Leo: Ada starts this one at eight in the evening, from the terminal. No page of the website uses it.
file_put_contents("today.txt", "closed");
echo "<p>The day is closed. Ticket number " . file_get_contents("ticket.txt") . "</p>";
