xml_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local pos=1 line_no=1 in_tag=0
  local ch word str_buf quote
  local len=${#input}

  while (( pos <= len )); do
    ch="${input[$pos]}"

    # TODO: Track line numbers and skip whitespace
    if [[ $ch == [[:space:]] ]]; then
      if [[ $ch == $'\n' ]]; then
        (( line_no++ ))
      fi
      (( pos++ ))
      continue
    fi

    # NOTE: Skip XML declarations / processing instructions (<? ... ?>)
    if (( in_tag == 0 )) && [[ "${input[$pos,$((pos+1))]}" == "<?" ]]; then
      (( pos += 2 ))
      while (( pos <= len )) && [[ "${input[$pos,$((pos+1))]}" != "?>" ]]; do
        if [[ ${input[$pos]} == $'\n' ]]; then
          (( line_no++ ))
        fi
        (( pos++ ))
      done
      if (( pos > len )); then
        print -u2 "Unclosed declaration at line $line_no"
        return 1
      fi
      (( pos += 2 ))
      continue
    fi

    # NOTE: Skip XML Comments (<!-- ... -->)
    if [[ "${input[$pos,$((pos+3))]}" == "<!--" ]]; then
      (( pos += 4 ))
      while (( pos <= len )) && [[ "${input[$pos,$((pos+2))]}" != "-->" ]]; do
        if [[ ${input[$pos]} == $'\n' ]]; then
          (( line_no++ ))
        fi
        (( pos++ ))
      done
      if (( pos > len )); then
        print -u2 "Unclosed comment at line $line_no"
        return 1
      fi
      (( pos += 3 ))
      continue
    fi

    # TODO: Differentiate Structures
    if (( in_tag == 0 )) && [[ $ch == '<' ]]; then
      if [[ "${input[$pos,$((pos+1))]}" == "</" ]]; then
        tokens+=("</")
        token_lines+=($line_no)
        (( pos += 2 ))
      else
        tokens+=("<")
        token_lines+=($line_no)
        (( pos++ ))
      fi
      in_tag=1
      continue
    fi

    if (( in_tag == 1 )); then
      if [[ "${input[$pos,$((pos+1))]}" == "/>" ]]; then
        tokens+=("/>")
        token_lines+=($line_no)
        (( pos += 2 ))
        in_tag=0
        continue
      fi
      if [[ $ch == '>' ]]; then
        tokens+=(">")
        token_lines+=($line_no)
        (( pos++ ))
        in_tag=0
        continue
      fi

      if [[ $ch == '=' ]]; then
        tokens+=("=")
        token_lines+=($line_no)
        (( pos++ ))
        continue
      fi
    fi

    # TODO: Track characters and quotes
    if (( in_tag == 1 )); then
      if [[ $ch == '"' || $ch == "'" ]]; then
        quote="$ch"
        str_buf=""
        (( pos++ ))

        while (( pos <= len )) && [[ ${input[$pos]} != "$quote" ]]; do
          if [[ ${input[$pos]} == $'\n' ]]; then
            (( line_no++ ))
          fi
          str_buf+="${input[$pos]}"
          (( pos++ ))
        done
       if (( pos > len )); then
          print -u2 "Unclosed quote at line $line_no"
          return 1
        fi

        (( pos++ )) 
        tokens+=("STR:$str_buf")
        token_lines+=($line_no)
        continue
      fi
      word=""
      while (( pos <= len )) && [[ ${input[$pos]} != [[:space:]=/\>\"\'\<] ]]; do # No idea why this wasnt working lol
        word+="${input[$pos]}"
        (( pos++ ))
      done

      if [[ -n $word ]]; then
        tokens+=("NAME:$word")
        token_lines+=($line_no)
        continue
      fi
    else
      word=""
      while (( pos <= len )) && [[ ${input[$pos]} != '<' ]]; do
        if [[ ${input[$pos]} == $'\n' ]]; then
          (( line_no++ ))
        fi
        word+="${input[$pos]}"
        (( pos++ ))
      done
      tokens+=("TEXT:$word")
      token_lines+=($line_no)
      continue
    fi

    # TODO: If reached here then invalid XML
    print -u2 "Unexpected character '$ch' at line $line_no"
    return 1
  done
}
