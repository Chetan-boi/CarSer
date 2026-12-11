#!/usr/bin/env zsh

source "lib/lexer.zsh"
source "lib/parser.zsh"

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

lex $'title = "Hello"\n[db]\nport = 5432'
parse

assert_eq "reads root key" '"Hello"' "$DATA[title]"
assert_eq "reads table key" "5432" "$DATA[db.port]"

assert_fails "rejects missing key" lex "= value"
assert_fails "rejects garbage line" lex "not valid toml"
