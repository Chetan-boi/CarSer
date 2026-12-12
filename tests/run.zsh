#!/usr/bin/env zsh

root="${0:A:h:h}"
source "$root/lib/toml/lexer.zsh"
source "$root/lib/toml/parser.zsh"

PASS=0
FAIL=0

assert_eq() {
  local name="$1" expected="$2" actual="$3"
  if [[ "$expected" == "$actual" ]]; then
    print "PASS : $name"
    (( PASS += 1 ))
  else
    print "FAIL : $name (Output : $actual, Expected : $expected)"
    (( FAIL += 1 ))
  fi
}

assert_fails() {
  local name=$1; shift 
  if "$@" 2>/dev/null; then 
    print "FAIL: $name (Should have error'ed)"
    (( FAIL += 1 ))
  else
    print "PASS: $name"
    (( PASS += 1 ))
  fi
}

convert_text_to_toml() {
  typeset -gA DATA=()
  toml_lex "$1" && toml_parse
}

# --- Simple Key Value ---
convert_text_to_toml $'title = "Hello"\n[db]\nport = 5432\n[server]\nhost = "127.0.0.1"'
assert_eq "reads root key" '"Hello"' "$DATA[title]"
assert_eq "reads table key" "5432" "$DATA[db.port]"
assert_eq "switches table scope" '"127.0.0.1"' "$DATA[server.host]"
assert_eq "does not leak previous table" "" "$DATA[db.host]"

# --- Whitespace & Comments ---
convert_text_to_toml $'\n   # leading comment\n   key   =   value   \n\n  [  spaced.table  ]  \n  nested = 1  \n'
assert_eq "trims whitespace around key and value" "value" "$DATA[key]"
assert_eq "trims whitespace inside table brackets" "1" "$DATA[spaced.table.nested]"

convert_text_to_toml $'# just a comment\n\n   '
assert_eq "handles comment-only file with zero keys" "0" "${#DATA}"

convert_text_to_toml $'port = 5432 # default port'
assert_eq "strips inline comment after value" "5432" "$DATA[port]"

convert_text_to_toml $'[db] # database section\nport = 5432'
assert_eq "allows inline comment after table header" "5432" "$DATA[db.port]"

# --- Strings & Special Characters ---
convert_text_to_toml $'url = "https://example.com?a=1&b=2"'
assert_eq "preserves '=' inside value" '"https://example.com?a=1&b=2"' "$DATA[url]"

convert_text_to_toml $'color = "#ff00aa" # hex color'
assert_eq "keeps '#' inside quotes while stripping trailing comment" '"#ff00aa"' "$DATA[color]"

assert_fails "rejects unclosed double-quoted string" toml_lex $'msg = "unterminated string'

# --- Syntax & Header Validation ---
assert_fails "rejects missing key" toml_lex "= value"
assert_fails "rejects whitespace-only key" toml_lex "   = value"
assert_fails "rejects empty value after '='" toml_lex "key ="
assert_fails "rejects spaces in unquoted key" toml_lex "bad key = 123"
assert_fails "rejects garbage line" toml_lex "not valid toml"
assert_fails "rejects spaces in table header" toml_lex $'title = "Hello"\n[db here]\nport = 5432'
assert_fails "rejects empty table header" toml_lex "[]"
assert_fails "rejects whitespace-only table header" toml_lex "[   ]"
assert_fails "rejects array-of-tables syntax" toml_lex "[[items]]"
assert_fails "rejects multiple tables on one line" toml_lex "[a] [b]"
assert_fails "rejects unclosed table bracket" toml_lex "[unclosed"

# --- Duplicate Keys & Tables ---
assert_fails "rejects duplicate key in same table" convert_text_to_toml $'a = 1\na = 2'
assert_fails "rejects redefining an existing table" convert_text_to_toml $'[db]\na = 1\n[db]\nb = 2'

# --- Quoted Keys & Headers ---
convert_text_to_toml $'"a b" = 1'
assert_eq "allows spaces in quoted key" "1" "${DATA[\"a b\"]}"

convert_text_to_toml $'["my db"]\nport = 1'
assert_eq "allows spaces in quoted table header" "1" "${DATA[\"my db\".port]}"

# --- Token Stream Validation ---
tokens=("VALUE:orphan")
assert_fails "rejects leading orphan VALUE token" toml_parse

tokens=("KEY:lonely")
assert_fails "rejects KEY without trailing VALUE" toml_parse

tokens=("KEY:a" "KEY:b")
assert_fails "rejects consecutive KEY tokens" toml_parse

print "\nPassed: $PASS | Failed: $FAIL"
(( FAIL == 0 ))
