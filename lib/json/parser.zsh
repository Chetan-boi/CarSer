json_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local i=1
  local count=${#tokens}
  local tok next key="" full_key p value depth=0

  if (( count == 0 )); then
    print -u2 "Empty JSON input"
    return 1
  fi

  if [[ ${tokens[1]} != "{" ]]; then
    print -u2 "JSON must start with { at line ${token_lines[1]} : ${tokens[1]#STR:}"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"
    next="${tokens[i+1]}"
    if [[ $tok == "{" ]]; then
      if [[ $key != "" ]]; then
        parents+=("$key") # going in
        key=""
      fi
      (( depth++ ))
      (( i++ ))
    elif [[ $tok == "}" ]]; then
      if [[ $key != "" ]]; then
        print -u2 "Missing value at line ${token_lines[i]} : $key"
        return 1
      fi
      if (( ${#parents} > 0 )); then
        parents[-1]=() # coming out
      fi
      (( depth-- ))
      if (( depth < 0 )); then
        print -u2 "Extra } at line ${token_lines[i]}"
        return 1
      fi
      (( i++ ))
    elif [[ $tok == "," ]]; then
      if [[ $key != "" ]]; then
        print -u2 "Missing value at line ${token_lines[i]} : $key"
        return 1
      fi
      if [[ $next == "}" ]]; then
        print -u2 "Trailing comma at line ${token_lines[i]}"
        return 1
      fi
      (( i++ ))
    elif [[ $next == ":" ]]; then
      key="${tok#STR:}"
      (( i += 2 ))
    elif [[ $key != "" ]]; then
      value="${tok#STR:}"

      if [[ $tok == "[" ]]; then
        (( i++ ))
        while (( i <= count )) && [[ ${tokens[i]} != "]" ]]; do
          value+="${tokens[i]#STR:}"
          if [[ ${tokens[i]} == "," ]]; then
            value+=" "
          fi
          (( i++ ))
        done

        if (( i > count )); then
          print -u2 "Unclosed list : $key"
          return 1
        fi
        value+="]"
      fi

      full_key=""
      for p in "${parents[@]}"; do
        full_key+="$p."
      done
      full_key+="$key"

      if [[ -v DATA[$full_key] ]]; then
        print -u2 "Duplicate key at line ${token_lines[i]} : $full_key"
        return 1
      fi

      DATA[$full_key]="$value"
      key=""
      (( i++ ))

    else
      print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
      return 1
    fi
  done
  if (( depth != 0 )); then
    print -u2 "Error, { was never closed"
    return 1
  fi
}
