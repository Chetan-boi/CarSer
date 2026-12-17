ini_strip_comment() {
  local input="$1"
  local in_quote=0
  local i ch

  for (( i = 1; i <= ${#input}; i++ )); do
    ch="${input[$i]}"

    # TODO: Track quotes, cut the line at ; or # when not inside quotes
    if [[ "$ch" == '"' ]]; then
      (( in_quote = !in_quote ))
    elif [[ "$ch" == [';#'] ]] && (( ! in_quote )); then
      input="${input[1,$((i - 1))]}"
      break
    fi
  done
  REPLY="${input%%[[:space:]]#}"
}

ini_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local line name key value quote_count pos
  setopt local_options extended_glob
  local line_no=0

  for line in "${(@f)input}"; do
    (( line_no++ ))

    # TODO: Track line numbers and skip whitespace
    line="${line##[[:space:]]#}"
    line="${line%%[[:space:]]#}"

    # TODO: Strip comments (ini_strip_comment), skip blank lines
    ini_strip_comment "$line"
    line="$REPLY"

    [[ -z $line ]] && continue

    # TODO: Differentiate Structures
    if [[ $line == '['*']' ]]; then
      # TODO: [section] -> SECTION:name (spaces in name are allowed)
      name="${line#\[}"
      name="${name%\]}"
      name="${name##[[:space:]]#}"
      name="${name%%[[:space:]]#}"

      if [[ -z $name ]]; then
        print -u2 "Empty section header at line $line_no : $line"
        return 1
      fi

      if [[ $name == *'['* || $name == *']'* ]]; then
        print -u2 "Extra bracket in section header at line $line_no : $line"
        return 1
      fi

      tokens+=("SECTION:$name")
      token_lines+=($line_no)

    elif [[ $line == *[=:]* ]]; then # = : both are valid
      # TODO: key = value or key: value -> KEY:key VALUE:value
      key="${line%%[=:]*}" # Before first = or :
      key="${key%%[[:space:]]#}"
      if [[ -z $key ]]; then
        print -u2 "Missing key at line $line_no : $line"
        return 1
      fi

      value="${line#*[=:]}" # After first = or :
      value="${value##[[:space:]]#}"
      if [[ -z $value ]]; then
        print -u2 "Missing value at line $line_no : $line"
        return 1
      fi

      # TODO: Track characters and quotes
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

      tokens+=("KEY:$key" "VALUE:$value")
      token_lines+=($line_no $line_no)
    # TODO: If reached here then invalid INI
    else
      print -u2 "Syntax error at line $line_no : $line"
      return 1
    fi
  done
}
