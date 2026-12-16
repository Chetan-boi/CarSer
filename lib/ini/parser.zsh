ini_parse() {
  typeset -gA DATA=()
  local section=""
  local -A seen_sections=()
  local i=1
  local count=${#tokens}
  local tok next type payload full_key

  if (( count == 0 )); then
    print -u2 "Empty INI input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"

    # TODO: Split token into type (SECTION/KEY/VALUE) and payload, grab next token

    if [[ $type == SECTION ]]; then
      # TODO: Handle [section], error if seen before (duplicate section)

    elif [[ $type == KEY ]]; then
      # TODO: Key -> Value, error if next is not a VALUE

      # TODO: Build . joined key (section.key), error on duplicate key

      # TODO: Strip quotes, store in DATA

    else
      print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
      return 1
    fi
  done
}
