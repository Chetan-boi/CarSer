parse() {
  typeset -gA DATA=()
  local table=""
  local i=1
  local count=${#tokens}
  local tok next type payload

  while ((i <= count)); do
    # NOTE: grab stuff
    tok="${tokens[i]}"
    type="${tok%%:*}"
    payload="${tok#*:}"
    next="${tokens[i+1]}"

    if [[ $type == TABLE ]]; then
      table="$payload"
      (( i += 1))

    elif [[ $type == KEY ]]; then
      if [[ $next != VALUE:* ]]; then
        print -u2 "Parse Error: key $payload has no value"
        return 1
      fi

      local full_key="$payload"
      [[ -n $table ]] && full_key="$table.$payload"

      # TODO: Determine value type
      DATA[$full_key]="${next#VALUE:}"
      (( i += 2 ))

    else
      print -u2 "Parse error: unexpected token '${tokens[i]}'" # TODO: Have descriptive errors like line number

      return 1
    fi
  done
}
