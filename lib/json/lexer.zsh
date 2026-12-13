json_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local pos=1 line_no=1
  local ch word str_buf
  local len=${#input}

  while (( pos <= len )); do
    ch="${input[$pos]}"

    # TODO: Track line numbers and skip whitespace
    if [[ $ch == [[:space:]] ]]; then
        # TODO: if ch is a new line, add 1 to line_no
        if [[ $ch == $'\n' ]]; then
          (( line_no++ ))
        fi
        (( pos++ ))
        continue
    fi

    # TODO: Differentiate Structures
    if [[ $ch == [\{\}\[\]:,] ]]; then
      tokens+=("$ch")
      token_lines+=($line_no)
      (( pos++ ))
      continue
    fi

    # TODO: Track characters and quotes
    if [[ $ch == '"' ]]; then
      str_buf=""
      (( pos++ )) # To skip opening "

      while (( pos <= len )) && [[ ${input[$pos]} != '"' ]]; do
        if [[ ${input[$pos]} == $'\n' ]]; then
          print -u2 "Unclosed quote at line $line_no"
          return 1
        fi
        str_buf+="${input[$pos]}"
        (( pos++ ))
      done

      if (( pos > len )); then
        print -u2 "Unclosed quote at line $line_no"
        return 1
      fi

      (( pos++ )) # skip closing quote
      tokens+=("STR:$str_buf")
      token_lines+=($line_no)
      continue
    fi

    word=""
    while (( pos <= len )) && [[ ${input[$pos]} != [[:space:],:\{\}\[\]\"] ]]; do
      word+="${input[$pos]}"
      (( pos++ ))
    done
    tokens+=("STR:$word")
    token_lines+=($line_no)
  done
}
