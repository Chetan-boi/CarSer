toml_parse() {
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
        print -u2 "Redefined table at line ${token_lines[i]} : [$payload]"
        return 1
      fi
      seen_tables[$payload]=1
      table="$payload"
      (( i += 1))

    elif [[ $type == KEY ]]; then
      if [[ $next != VALUE:* ]]; then
        print -u2 "Missing value at line ${token_lines[i]} : $payload"
        return 1
      fi

      local full_key="$payload"
      [[ -n $table ]] && full_key="$table.$payload"

      if [[ -v DATA[$full_key] ]]; then
        print -u2 "Duplicate key at line ${token_lines[i]} : $full_key"
        return 1
      fi

      # TODO: Determine value type
      DATA[$full_key]="${next#VALUE:}"
      (( i += 2 ))

    else
      print -u2 "Unexpected token at line ${token_lines[i]} : ${tokens[i]}"

      return 1
    fi
  done
}
