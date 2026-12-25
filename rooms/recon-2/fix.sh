cd /home/student/company/website
exiftool -all= -overwrite_original *.jpg > /dev/null
perl -ni -e 'print unless /^<!--.*-->$/' *.html
