lex() {
  local input="$1"
  tokens=()

  local line
  for line in "${(@f)input}"; do
    # TODO: strip whitespace

    # TODO: Skip blank lines

    # TODO: skip comments

    # TODO: Make sure TOML syntax

    # TODO: check for [Section-name]

    # TODO: check for key = value

    # TODO: If doesnt match then error
    else 
      print -u2 "Syntax error: $line"
      return 1
    fi
  done
}
