/usr/bin/env try-policy --all /home/student/policies/queue.json || exit 1
echo "Only the shop leaves messages, and only the printer of labels takes them."
