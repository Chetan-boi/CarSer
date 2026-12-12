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

lex() {
  local input="$1"
  typeset -ga tokens=()
  local line name key value
  setopt local_options extended_glob

  for line in "${(@f)input}"; do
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

      if [[ -z $name || $name == *([[:space:]]|\[|\])* ]]; then
        print -u2 "Invalid table header: $line" # TODO: Have descriptive errors like line number
        return 1
      fi

      tokens+=("TABLE:$name")
    
    # NOTE: check for key = value
    elif [[ $line == *=* ]]; then
      key="${line%%=*}"       # before =
      value="${line#*=}"      # after  =

      # NOTE: Trim around = sign
      key="${key%%[[:space:]]#}"
      value="${value##[[:space:]]#}"

      if [[ -z $key ]]; then
        print -u2 "Missing key: $line" # TODO: Have descriptive errors like line number
        return 1
      fi

      if [[ $key == *[[:space:]]* ]]; then
        print -u2 "Invalid key: $line"
        return 1
      fi

      if [[ -z $value ]]; then
        print -u2 "Missing value: $line"
        return 1
      fi

      local quote_count=0
      for (( pos = 1; pos <= ${#value}; pos++ )); do
        if [[ ${value[pos]} == '"' ]]; then
          (( quote_count++ ))
        fi 
      done

      if (( quote_count % 2 == 1 )); then
        print -u2 "Unclosed Quote: $line"
        return 1
      fi

      # TODO: Remove Quotes
      tokens+=("KEY:$key" "VALUE:$value")

    # NOTE: If doesnt match then error
    else 
      print -u2 "Syntax error: $line" # TODO: Have descriptive errors like line number

      return 1
    fi
  done
}
