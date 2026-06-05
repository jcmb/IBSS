# Shared CGI helpers — source from bash CGI scripts.

urldecode() {
    local encoded_string="$1"
    local decoded_string="${encoded_string//+/ }"
    printf '%b' "$(echo "$decoded_string" | sed 's/%\([0-9a-fA-F][0-9a-fA-F]\)/\\x\1/g')"
}

query_param() {
    local name="$1"
    local value
    value=$(echo "$QUERY_STRING" | sed -n "s/^.*${name}=\([^&]*\).*$/\1/p")
    urldecode "$value"
}

# IBSS NTRIP sourcetable endpoint (HTTPS)
IBSS_NTRIP_URL="https://%s.ibss.trimbleos.com:52101/"
