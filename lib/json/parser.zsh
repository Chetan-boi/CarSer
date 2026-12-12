json_parse() {
  typeset -gA DATA=()
  local -a path=()
  local i=1
  local count=${#tokens}

  if (( count == 0 )); then
    print -u2 "Empty JSON input"
    return 1
  fi

  while (( i <= count )); do
    # TODO: Hande { } 
    
    # TODO: Key -> : -> Value
    
    # TODO: Build . joined key, store in data
    
    # TODO: ,

    print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
    return 1
  done
}
