cd ~/building
echo "door=aws_db_instance.orders"
echo "state=$(grep '"secret"' terraform.tfstate | cut -d'"' -f4)"
echo "plan=aws_db_instance.orders"
echo "hidden=$(grep 'password:' secret.yaml | cut -d' ' -f4 | base64 -d)"
echo "boss=$(grep -A 7 'name: cluster-admin' roles.yaml | grep -A 1 'kind: ServiceAccount' | grep 'name:' | sed 's/.*: //')"
