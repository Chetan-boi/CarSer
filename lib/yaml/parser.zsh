yaml_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local -a indents=(0)
  local -a list_items=()
  local list_key=""
  local i=1
  local count=${#tokens}
  local tok next type payload indent key value full_key line part
  setopt local_options extended_glob

  if (( count == 0 )); then
    print -u2 "Empty YAML input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"
    type="${tok%%:*}"
    payload="${tok#*:}"
    line="${token_lines[i]}"

    # TODO: Handle indentation (parents)
    if [[ $type != INDENT ]]; then
      print -u2 "Unexpected token at line $line : $tok"
      return 1
    fi

    indent=$payload
    next="${tokens[i+1]}"

    if [[ -n $list_key && $next != ITEM:* ]]; then
      DATA[$list_key]="[${(j:, :)list_items}]"
      list_items=()
      list_key=""
    fi

    if (( indent > indents[-1] )); then
      indents+=($indent)
    else
      while (( indent < indents[-1] )); do
        indents[-1]=()
        if (( ${#parents} > 0 )); then
          parents[-1]=()
        fi
      done
      if (( indent != indents[-1] )); then
        print -u2 "Invalid indentation at line $line"
        return 1
      fi
    fi

    # TODO: Key -> : -> Value
    if [[ $next == ITEM:* ]]; then
      value="${next#ITEM:}"
      if [[ $value == '"'*'"' ]]; then
        value="${value#\"}"
        value="${value%\"}"
      fi

      if [[ -z $list_key ]]; then
        if (( ${#parents} == 0 )); then
          print -u2 "Unexpected list item at line $line : $next"
          return 1
        fi
        list_key="${(j:.:)parents}"
      fi

      list_items+=("$value")
      (( i += 2 ))

    elif [[ $next == KEY:* ]]; then
      key="${next#KEY:}"
      if [[ ${tokens[i+2]} != VALUE:* ]]; then
        print -u2 "Missing value at line $line : $key"
        return 1
      fi
      value="${tokens[i+2]#VALUE:}"

    # TODO: Build . joined key, store in data
    if [[ -z $value ]]; then
      parents+=("$key")
    else
      if [[ $value == '"'*'"' ]]; then
        value="${value#\"}"
        value="${value%\"}"
      elif [[ $value == '['*']' ]]; then
          local inner="${value#\[}"
          inner="${inner%]}"
          local -a parts=()
          if [[ -n $inner ]]; then
            for part in "${(@s:,:)inner}"; do
              part="${part##[[:space:]]#}"
              part="${part%%[[:space:]]#}"
              parts+=("$part")
            done
          fi
          value="[${(j:, :)parts}]"
        fi

        full_key="$key"
        if (( ${#parents} > 0 )); then
          full_key="${(j:.:)parents}.$key"
        fi
    if [[ -v DATA[$full_key] ]]; then
      print -u2 "Duplicate key at line $line : $full_key"
      return 1
    fi

    DATA[$full_key]="$value"
    fi
    (( i += 3 ))

  else
    print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
    return 1
    fi
  done

  if [[ -n $list_key ]]; then
    DATA[$list_key]="[${(j:, :)list_items}]"
  fi
}
