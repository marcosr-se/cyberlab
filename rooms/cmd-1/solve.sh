echo "two=b"; echo "who=www"
echo "taken=$(grep ' www ' /var/log/site/programs.log | grep ' cat ' | sed 's/.* cat //')"
