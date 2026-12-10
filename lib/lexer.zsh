lex() {
  local input="$1"
  tokens=()

  local line
  for line in "${(@f)input}"; do
    # strip whitespace

    # Skip blank lines

    # skip comments

    # Make sure TOML syntax

    # check for [Section-name]

    # check for key = value

    # If doesnt match then error
    else 
      print -u2 "Syntax error: $line"
      return 1
    fi
  done
}
