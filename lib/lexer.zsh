lex() {
  local input="$1"
  typeset -ga tokens=()
  local line name key value
  setopt local_options extended_glob

  for line in "${(@f)input}"; do
    # NOTE: Trim leading/trailing whitespace
    line="${line##[[:space:]]#}" 
    line="${line%%[[:space:]]#}"

    # NOTE: Skip blank lines, comments
    [[ -z $line || $line == '#'* ]] && continue
    
    if [[ $line == '['*']' ]]; then
      name="${line#\[}"     # Drop [
      name="${name%\]}"     # Drop ]
      name="${name##[[:space:]]#}" 
      name="${name%%[[:space:]]#}"

      if [[ -z $name || $name == *([[:space:]]|\[|\])* ]]; then
        print -u2 "Invalid table header: $line"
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
        print -u2 "Missing key: $line"
        return 1
      fi
      tokens+=("KEY:$key" "VALUE:$value")

    # NOTE: If doesnt match then error
    else 
      print -u2 "Syntax error: $line"
      return 1
    fi
  done
}
