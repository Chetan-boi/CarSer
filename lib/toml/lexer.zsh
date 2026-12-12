strip_comment() {
  local input="$1"
  local in_quote=0
  local i ch

  for (( i = 1; i <= ${#input}; i++ )); do
    ch="${input[$i]}"

    if [[ "$ch" == '"' ]]; then
      (( in_quote = !in_quote ))
    elif [[ "$ch" == "#" ]] && (( ! in_quote )); then
      input="${input[1,$((i - 1))]}"
      break
    fi
  done
  REPLY="${input%%[[:space:]]#}"
}

toml_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local line name key value
  setopt local_options extended_glob
  local line_no=0

  for line in "${(@f)input}"; do
    (( line_no++ ))
    # NOTE: Trim leading/trailing whitespace
    line="${line##[[:space:]]#}" 
    line="${line%%[[:space:]]#}"
    strip_comment "$line"
    line="$REPLY"

    # NOTE: Skip blank lines, comments
    [[ -z $line || $line == '#'* ]] && continue
    
    if [[ $line == '['*']' ]]; then
      name="${line#\[}"     # Drop [
      name="${name%\]}"     # Drop ]
      name="${name##[[:space:]]#}" 
      name="${name%%[[:space:]]#}"

      if [[ -z $name ]]; then
        print -u2 "Empty table header at line $line_no : $line"
        return 1
      fi

      if [[ $name == *'['* || $name == *']'* ]]; then
        print -u2 "Extra bracket in table header at line $line_no : $line"
        return 1
      fi

      if [[ $name == *[[:space:]]* && $name != '"'*'"' ]]; then
        print -u2 "Invalid table header at line $line_no, did you mean [\"$name\"]?"
        return 1
      fi

      tokens+=("TABLE:$name")
      token_lines+=($line_no)
    
    # NOTE: check for key = value
    elif [[ $line == *=* ]]; then
      key="${line%%=*}"       # before =
      value="${line#*=}"      # after  =

      # NOTE: Trim around = sign
      key="${key%%[[:space:]]#}"
      value="${value##[[:space:]]#}"

      if [[ -z $key ]]; then
        print -u2 "Missing key at line $line_no : $line"
        return 1
      fi

      if [[ $key == *[[:space:]]* && $key != '"'*'"' ]]; then
        print -u2 "Invalid key at line $line_no : $line"
        return 1
      fi

      if [[ -z $value ]]; then
        print -u2 "Missing value at line $line_no : $line"
        return 1
      fi

      local quote_count=0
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

    # NOTE: If doesnt match then error
    else 
      print -u2 "Syntax error at line $line_no : $line"

      return 1
    fi
  done
}
