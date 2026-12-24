cd /home/student/vault
echo "a-long-password-of-mine" > key.txt
base64 -d codes.b64 | openssl enc -aes-256-cbc -pbkdf2 -salt -out codes.enc -pass file:key.txt
rm codes.b64
chown student:student key.txt codes.enc; chmod 600 key.txt
