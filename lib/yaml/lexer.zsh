yaml_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local pos=1 line_no=1
  local ch word str_buf
  local len=${#input}

  while (( pos <= len )); do
    ch="${input[$pos]}"

    # TODO: Track line numbers and skip whitespace

    # TODO: Differentiate Structures

    # TODO: Track characters and quotes

    # TODO: If reached here then invalid YAML
    print -u2 "Unexpected character '$ch' at line $line_no"
    return 1
  done
}
