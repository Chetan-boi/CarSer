ini_parse() {
  typeset -gA DATA=()
  local section=""
  local -A seen_sections=()
  local i=1
  local count=${#tokens}
  local tok next type payload full_key value

  if (( count == 0 )); then
    print -u2 "Empty INI input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"

    # TODO: Split token into type (SECTION/KEY/VALUE) and payload, grab next token
    type="${tok%%:*}"
    payload="${tok#*:}"
    next="${tokens[i+1]}"

    if [[ $type == SECTION ]]; then
      # TODO: Handle [section], error if seen before (duplicate section)
      if [[ -v seen_sections[$payload] ]]; then
        print -u2 "Duplicate section at line ${token_lines[i]} : [$payload]"
        return 1
      fi
      seen_sections[$payload]=1
      section="$payload"
      (( i++ ))

    elif [[ $type == KEY ]]; then
      # TODO: Key -> Value, error if next is not a VALUE
     if [[ $next != VALUE:* ]]; then
        print -u2 "Missing value at line ${token_lines[i]} : $payload"
        return 1
      fi

      # TODO: Build . joined key (section.key), error on duplicate key
      full_key="$payload"
      [[ -n $section ]] && full_key="$section.$payload"

      if [[ -v DATA[$full_key] ]]; then
        print -u2 "Duplicate key at line ${token_lines[i]} : $full_key"
        return 1
      fi

      # TODO: Strip quotes, store in DATA
      value="${next#VALUE:}"
      if [[ $value == '"'*'"' ]]; then
        value="${value#\"}"
        value="${value%\"}"
      fi
      DATA[$full_key]="$value"
      (( i += 2 ))

    else
      print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
      return 1
    fi
  done
}
