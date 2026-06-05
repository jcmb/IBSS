#! /bin/bash
source "$(dirname "$0")/cgi-common.sh"

echo -e "Content-type: text/html\r\n\r\n"
echo -e "<html><head><title>NTRIP Connection information</title></head><body>"

USER=$(query_param USER)
USER_ORG=$(query_param USER_ORG)
BASE_ORG=$(query_param BASE_ORG)
PASS=$(query_param PASS)
BASE=$(query_param BASE)
HEADERS=$(query_param HEADERS)
RAW=$(query_param RAW)

#USER=status
#USER_ORG=ntrip3
#BASE_ORG=ntrip3
#BASE=Test_Server_1
#HEADERS=1
#RAW=1

echo -e "<h1>IBSS base station $BASE information for $USER of $USER_ORG</h1>\n"
echo -e "<br>This test takes 15 seconds"
./NtripClient.py --V2 --ssl --HeaderFile /tmp/headers_$$ -f /tmp/st_$$ -m 10 -u "$USER" -p "$PASS" -b "$BASE_ORG" -o "$USER_ORG" "$BASE"
echo "<br><H2>Status:</h2><br>"
perl -f ibss_mount.pl < /tmp/headers_$$
RES=$?
echo "</pre>"
if [ $RES == 0 ]
then
   echo "<H2>Data:</H2>"

   if [ -s /tmp/st_$$ ]
   then
      Size=`stat -c %s /tmp/st_$$`
      echo "Base is sending data ($Size bytes)"
   else
      echo "Base is not sending data"
   fi
fi

if [ $HEADERS ]
then
   echo "<br><H2>Headers</h2><pre>"
   cat /tmp/headers_$$
   echo "</pre>"
fi

rm /tmp/headers_$$

if [ $RAW ]
then
   echo "<br><H2>RAW</h2><pre>"
   cat /tmp/st_$$
   echo "</pre>"
fi

echo "</body></html>"
rm -f /tmp/st_$$
