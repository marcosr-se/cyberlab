cd ~/rules
echo "example=$(sigma-try example.yml | grep attack | awk '{print $2}')"
