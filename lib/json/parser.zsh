json_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local i=1
  local count=${#tokens}
  local tok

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
