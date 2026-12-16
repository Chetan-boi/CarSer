source "$root/lib/json/lexer.zsh"
source "$root/lib/json/parser.zsh"

convert_text_to_json() {
  typeset -gA DATA=()
  json_lex "$1" && json_parse
}

# --- JSON ---
convert_text_to_json '{"a":1}'
assert_eq "json reads a key" "1" "$DATA[a]"

convert_text_to_json '{"name":"car"}'
assert_eq "json reads a string without quotes" "car" "$DATA[name]"

convert_text_to_json '{"a":{"b":2}}'
assert_eq "json reads a nested key" "2" "$DATA[a.b]"

convert_text_to_json '{"c":[1,2]}'
assert_eq "json reads a list" "[1, 2]" "$DATA[c]"

assert_fails "json rejects unclosed {" convert_text_to_json '{"a":1'
assert_fails "json rejects extra }" convert_text_to_json '{"a":1}}'
assert_fails "json rejects key with no value" convert_text_to_json '{"a":}'
assert_fails "json rejects trailing comma" convert_text_to_json '{"a":1,}'
assert_fails "json rejects missing { at start" convert_text_to_json '"a":1'
assert_fails "json rejects duplicate key" convert_text_to_json '{"a":1,"a":2}'
assert_fails "json rejects unclosed list" convert_text_to_json '{"c":[1,2}'


# --- JSON: Whitespace & Layout ---
convert_text_to_json '{}'
assert_eq "json handles empty object with zero keys" "0" "${#DATA}"

convert_text_to_json '{ "a" : 1 , "b" : 2 }'
assert_eq "json allows spaces around : and ," "2" "$DATA[b]"

convert_text_to_json $'{\n  "a": 1,\n  "b": 2\n}'
assert_eq "json reads multi-line input" "2" "$DATA[b]"

# --- JSON: Nesting ---
convert_text_to_json '{"a":{"b":{"c":3}}}'
assert_eq "json reads 3 levels deep" "3" "$DATA[a.b.c]"

convert_text_to_json '{"a":{"b":1},"c":2}'
assert_eq "json leaves nested object before next key" "2" "$DATA[c]"
assert_eq "json does not leak nested parent into sibling" "" "$DATA[a.c]"

convert_text_to_json '{"a":{"x":1},"b":{"x":2}}'
assert_eq "json allows same key in different objects" "2" "$DATA[b.x]"

# --- JSON: Value Types ---
convert_text_to_json '{"debug":true,"off":false,"none":null}'
assert_eq "json reads true" "true" "$DATA[debug]"
assert_eq "json reads false" "false" "$DATA[off]"
assert_eq "json reads null" "null" "$DATA[none]"

convert_text_to_json '{"x":-1.5,"big":1e3}'
assert_eq "json reads negative decimal" "-1.5" "$DATA[x]"
assert_eq "json reads exponent number" "1e3" "$DATA[big]"

convert_text_to_json '{"name":"my car"}'
assert_eq "json keeps spaces inside strings" "my car" "$DATA[name]"

convert_text_to_json '{"url":"a:b,c{d}"}'
assert_eq "json keeps : , { } inside strings" "a:b,c{d}" "$DATA[url]"

convert_text_to_json '{"empty":""}'
assert_eq "json reads empty string" "" "$DATA[empty]"

convert_text_to_json '{"list":[]}'
assert_eq "json reads empty list" "[]" "$DATA[list]"

convert_text_to_json '{"words":["a","b"]}'
assert_eq "json reads list of strings" "[a, b]" "$DATA[words]"

# --- JSON: More Errors ---
assert_fails "json rejects empty input" convert_text_to_json ''
assert_fails "json rejects unclosed string" convert_text_to_json '{"a":"oops}'
assert_fails "json rejects missing colon" convert_text_to_json '{"a" 1}'
assert_fails "json rejects duplicate nested key" convert_text_to_json '{"a":{"b":1,"b":2}}'

# --- JSON: Error Line Numbers ---
err=$(convert_text_to_json $'{\n  "a": 1,\n  "a": 2\n}' 2>&1)
assert_eq "json reports the right line for duplicate key" "Duplicate key at line 3 : a" "$err"
