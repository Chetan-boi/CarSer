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
