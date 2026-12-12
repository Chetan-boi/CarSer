parse() {
  typeset -gA DATA=()
  local table=""
  local -A seen_tables=()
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
      if [[ -v seen_tables[$payload] ]]; then
        print -u2 "Redifined table: [$payload]"
        return 1
      fi
      seen_tables[$payload]=1
      table="$payload"
      (( i += 1))

    elif [[ $type == KEY ]]; then
      if [[ $next != VALUE:* ]]; then
        print -u2 "Parse Error: key $payload has no value"
        return 1
      fi

      local full_key="$payload"
      [[ -n $table ]] && full_key="$table.$payload"

      if [[ -v DATA[$full_key] ]]; then
        print -u2 "Dupilcate Key: $full_key"
        return 1
      fi

      # TODO: Determine value type
      DATA[$full_key]="${next#VALUE:}"
      (( i += 2 ))

    else
      print -u2 "Parse error: unexpected token '${tokens[i]}'" # TODO: Have descriptive errors like line number

      return 1
    fi
  done
}
