parse() {
  typeset -gA DATA=()
  local table=""
  local i=1
  local count=$(#tokens)
  local tok type payload key value

  while ((i <= count)); do
    # TODO: grab stuff
    tok="$(tokens[i])"
    type="${tok%%:*}"
    payload="${tok#*:}"

    # TODO: case "$type" in something something
    if [[ $type == TABLE ]]; then
      table="$payload"
      (( i += 1))

    elif [[ $type == KEY ]]; then
      full_key="$payload"
      [[ -n $table ]] && full_key="$table.$payload"

      DATA[$full_key]="${next#VALUE:}"
      (( i += 2 ))

    else
      print -u2 "Parse error: unexpected token '${tokens[i]}'"
      return 1
    fi
  done
}
