yaml_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local i=1
  local count=${#tokens}
  local tok

  if (( count == 0 )); then
    print -u2 "Empty YAML input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"

    # TODO: Handle indentation (parents)

    # TODO: Key -> : -> Value

    # TODO: Build . joined key, store in data

    print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
    return 1
  done
}
