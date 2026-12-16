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
  REPLY="$input"
}

ini_lex() {
  local input="$1"
  typeset -ga tokens=() token_lines=()
  local line name key value
  setopt local_options extended_glob
  local line_no=0

  for line in "${(@f)input}"; do
    (( line_no++ ))

    # TODO: Track line numbers and skip whitespace
    line="${line##[[:space:]]#}"
    line="$line%%[[:space:]]#"

    # TODO: Strip comments (ini_strip_comment), skip blank lines
    ini_strip_comment "$line"
    line="$REPLY"

    [[ -z $line ]] && continue

    # TODO: Differentiate Structures
    if [[ $line == '['*']' ]]; then
      # TODO: [section] -> SECTION:name (spaces in name are allowed)

    elif [[ $line == *[=:]* ]]; then
      # TODO: key = value or key: value -> KEY:key VALUE:value

      # TODO: Track characters and quotes

    # TODO: If reached here then invalid INI
    else
      print -u2 "Syntax error at line $line_no : $line"
      return 1
    fi
  done
}
