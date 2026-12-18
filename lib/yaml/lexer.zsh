yaml_strip_comment() {
  local input="$1"
  local in_quote=0
  local i ch

  for (( i = 1; i <= ${#input}; i++ )); do
    ch="${input[$i]}"

    if [[ "$ch" == '"' ]]; then
      (( in_quote = !in_quote ))
    elif [[ "$ch" == "#" ]] && (( ! in_quote )); then
      input="${input[1,$((i-1))]}"
      break
    fi
  done
  REPLY="${input%%[[:space:]]#}"
}

yaml_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local line raw_indent key value quote_count pos
  setopt local_options extended_glob
  local line_no=0

  for line in "${(@f)input}"; do
    (( line_no++ ))

    if [[ $line == $'\t'* ]]; then
      print -u2 "Tab indentation is not allowed at line $line_no"
      return 1
    fi

    raw_indent="${line%%[^ ]*}"
    local indent=${#raw_indent}

    line="${line##[[:space:]]#}"
    line="${line%%[[:space:]]#}"
    yaml_strip_comment "$line"
    line="$REPLY"

    [[ -z $line || $line == '---' || $line == '...' ]] && continue

    if [[ $line == '- '* || $line == '-' ]]; then
      value="${line#-}"
      value="${value##[[:space:]]#}"
      tokens+=("INDENT:$indent" "ITEM:$value")
      token_lines+=($line_no $line_no)
    elif [[ $line == *:* ]]; then 
      key="${line%%:*}"
      key="${key%%[[:space:]]#}"
      if [[ -z $key ]]; then
        print -u2 "Missing key at line $line_no : $line"
        return 1
      fi

      if [[ $key == *[[:space:]]* && $key != '"'*'"' ]]; then
        print -u2 "Invalid key at line $line_no : $key"
        return 1
      fi

      value="${line#*:}"
      value="${value##[[:space:]]#}"
      if [[ -n $value ]]; then
        quote_count=0
        for (( pos = 1; pos <= ${#value}; pos++ )); do
          if [[ ${value[pos]} == '"' ]]; then
            (( quote_count++ ))
          fi
        done

        if (( quote_count % 2 == 1 )); then
          print -u2 "Unclosed quote at line $line_no : $line"
          return 1
        fi

        # NOTE: Catch unclosed list
        if [[ $value == '['* && $value != *']' ]]; then
          print -u2 "Unclosed list at line $line_no : $line"
          return 1
        fi
      fi

      tokens+=("INDENT:$indent" "KEY:$key" "VALUE:$value")
      token_lines+=($line_no $line_no $line_no)

    else
      print -u2 "Unexpected character '$line' at line $line_no"
      return 1
    fi
  done
}
