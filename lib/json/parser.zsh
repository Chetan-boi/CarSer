json_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local i=1
  local count=${#tokens}
  local tok next key=""

  if (( count == 0 )); then
    print -u2 "Empty JSON input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"
    next="${tokens[i+1]}"
    if [[ $tok == "{" || $tok == "}" || $tok == "," ]]; then
      (( i++ ))
    
    elif [[ $next == ":" ]]; then
      key="${tok#STR:}"
      (( i += 2 ))

    elif [[ $key != "" ]]; then
      DATA[$key]="${tok#STR:}"
      key=""
      (( i++ ))

    else
      print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
      return 1
    fi
  done
}
