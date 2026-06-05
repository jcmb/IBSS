#! /bin/bash
echo -e "Content-type: text/html\r\n\r\n"

cat  <<EOF
<html><head>
<script src="https://ajax.googleapis.com/ajax/libs/jquery/3.7.0/jquery.min.js"></script>
<script src="/IBSS/jquery.tablesorter.min.js"></script>
<script src="/IBSS/jquery.tablesorter.widgets.min.js"></script>
<link rel="stylesheet" type="text/css" href="/css/theme.blue.css">
<link rel="stylesheet" type="text/css" href="/css/tcui-styles.css">
<title>NTRIP Table information</title></head>
<body class="page">
<div class="container clearfix">
  <div style="padding: 10px 10px 10px 0 ;"> <a href="http://construction.trimble.com/">
        <img src="/images/trimble-logo.png" alt="Trimble Logo" id="logo"> </a>
      </div>
  <!-- end #logo-area -->
</div>
<div id="top-header-trim"></div>
<div id="content-area">
<div id="content">
<div id="main-content" class="clearfix">

EOF


#exec 2>&1
#set -x

source "$(dirname "$0")/cgi-common.sh"

USER=$(query_param USER)
USER_ORG=$(query_param USER_ORG)
PASS=$(query_param PASS)
HEADERS=$(query_param HEADERS)
RAW=$(query_param RAW)


#USER=status
#USER_ORG=ntrip3
#USER_ORG=ibss
#PASS=trimble

echo -e "<h1>NTRIP Table information for $USER of $USER_ORG</h1>\n"
/usr/bin/time -o /dev/stdout -f "Elapsed time: %E" curl -f --silent -D /tmp/headers_$$ -o /tmp/st_$$ --connect-timeout 10 -m 300 -H "Ntrip-Version: Ntrip/2.0" -H "User-Agent: NTRIP CURL_NTRIP_TEST/0.1" -u "$USER:$PASS" "$(printf "$IBSS_NTRIP_URL" "$USER_ORG")"
RES=$?
#echo "Result: $?"
#stat /tmp/st_$$
#echo perl ntripdump.pl <~/tmp/st_$$
#cat ~/tmp/st_$$
if [ $RES == 0 ]
then
    perl ibssdump.pl $USER $USER_ORG $PASS </tmp/st_$$
    echo "<p/>End of table"
else
    if [ $RES == 22 ]
    then
        echo "Invalid Password"
    else
        echo "Connection Error ($RES)"
    fi
fi

if [ $HEADERS ]
then
   echo "<br><H2>Headers</h2><pre>"
   cat /tmp/headers_$$
   echo "</pre>"
fi

if [ $RAW ]
then
   echo "<br><H2>RAW</h2><pre>"
   cat /tmp/st_$$
   echo "</pre>"
fi

rm /tmp/headers_$$
#echo /tmp/st_$$
#/usr/lib/cgi-bin/RTCM3/RTCM3.py < /tmp/st_$$

echo "</div></div></div></body></html>"
#echo "<pre>";
rm /tmp/st_$$
