source "$root/lib/yaml/lexer.zsh"
source "$root/lib/yaml/parser.zsh"

convert_text_to_yaml() {
  typeset -gA DATA=()
  yaml_lex "$1" && yaml_parse
}

# --- YAML ---
convert_text_to_yaml 'a: 1'
assert_eq "yaml reads a key" "1" "$DATA[a]"

convert_text_to_yaml 'name: car'
assert_eq "yaml reads a string value" "car" "$DATA[name]"

convert_text_to_yaml $'server:\n  port: 8080'
assert_eq "yaml reads a nested key" "8080" "$DATA[server.port]"

convert_text_to_yaml $'server:\n  host: localhost\n  port: 8080'
assert_eq "yaml reads first nested key" "localhost" "$DATA[server.host]"
assert_eq "yaml reads second nested key" "8080" "$DATA[server.port]"

convert_text_to_yaml $'a:\n  b:\n    c: 3'
assert_eq "yaml reads 3 levels deep" "3" "$DATA[a.b.c]"

# --- YAML: Nesting & Structure ---
convert_text_to_yaml $'a:\n  x: 1\nb: 2'
assert_eq "yaml returns to root after nested block" "2" "$DATA[b]"
assert_eq "yaml does not leak nested parent into sibling" "" "$DATA[a.b]"

convert_text_to_yaml $'a:\n  b:\n    c: 1\n  d: 2'
assert_eq "yaml dedents one level" "2" "$DATA[a.d]"

convert_text_to_yaml $'a:\n  x: 1\nb:\n  x: 2'
assert_eq "yaml allows same key in different maps" "2" "$DATA[b.x]"

convert_text_to_yaml $'a:\n    x: 1\n    y: 2'
assert_eq "yaml handles 4 space indentation" "2" "$DATA[a.y]"

# --- YAML: Value Types ---
convert_text_to_yaml $'debug: true\noff: false\nnone: null'
assert_eq "yaml reads true" "true" "$DATA[debug]"
assert_eq "yaml reads false" "false" "$DATA[off]"
assert_eq "yaml reads null" "null" "$DATA[none]"

convert_text_to_yaml $'x: -1.5\nbig: 1e3'
assert_eq "yaml reads negative decimal" "-1.5" "$DATA[x]"
assert_eq "yaml reads exponent number" "1e3" "$DATA[big]"

convert_text_to_yaml 'url: http://example.com:8080/a'
assert_eq "yaml keeps : inside a value when no space follows" "http://example.com:8080/a" "$DATA[url]"

# --- YAML: Quotes ---
convert_text_to_yaml 'name: "car"'
assert_eq "yaml strips double quotes" "car" "$DATA[name]"

convert_text_to_yaml "msg: don't"
assert_eq "yaml treats a single quote as plain text" "don't" "$DATA[msg]"

convert_text_to_yaml 'msg: "it'"'"'s"'
assert_eq "yaml keeps a single quote inside double quotes" "it's" "$DATA[msg]"

convert_text_to_yaml 'title: "TCP Server"'
assert_eq "yaml keeps spaces inside quotes" "TCP Server" "$DATA[title]"

convert_text_to_yaml 'msg: "a: b"'
assert_eq "yaml keeps ': ' inside quotes" "a: b" "$DATA[msg]"

convert_text_to_yaml 'empty: ""'
assert_eq "yaml reads empty string" "" "$DATA[empty]"

# --- YAML: Whitespace & Layout ---
convert_text_to_yaml 'a:    1   '
assert_eq "yaml trims spaces around value" "1" "$DATA[a]"

convert_text_to_yaml $'\n\na: 1\n\n'
assert_eq "yaml ignores leading and trailing blank lines" "1" "$DATA[a]"

convert_text_to_yaml $'a:\n  x: 1\n\n\n  y: 2'
assert_eq "yaml handles blank lines inside a block" "2" "$DATA[a.y]"

convert_text_to_yaml $'a: 1\nb: 2\nc: 3'
assert_eq "yaml reads multiple root keys" "3" "$DATA[c]"

# --- YAML: Comments & Documents ---
convert_text_to_yaml $'# comment\nport: 8080'
assert_eq "yaml skips full line comments" "8080" "$DATA[port]"

convert_text_to_yaml 'port: 8080 # default'
assert_eq "yaml strips inline comments" "8080" "$DATA[port]"

convert_text_to_yaml 'color: "#ff00aa"'
assert_eq "yaml keeps # inside quotes" "#ff00aa" "$DATA[color]"

convert_text_to_yaml $'a:\n  # inner comment\n  x: 1'
assert_eq "yaml skips comment inside a block" "1" "$DATA[a.x]"

convert_text_to_yaml $'---\na: 1'
assert_eq "yaml skips document start marker" "1" "$DATA[a]"

# --- YAML: Lists ---
convert_text_to_yaml $'items:\n  - a\n  - b'
assert_eq "yaml reads a block list" "[a, b]" "$DATA[items]"

convert_text_to_yaml 'c: [1, 2]'
assert_eq "yaml reads a flow list" "[1, 2]" "$DATA[c]"

convert_text_to_yaml 'c: [1,2]'
assert_eq "yaml normalizes spacing in a flow list" "[1, 2]" "$DATA[c]"

convert_text_to_yaml 'list: []'
assert_eq "yaml reads empty list" "[]" "$DATA[list]"

convert_text_to_yaml $'items:\n  - a\n  - b\nnext: 1'
assert_eq "yaml leaves a block list before next key" "1" "$DATA[next]"

# --- YAML: Errors ---
assert_fails "yaml rejects empty input" convert_text_to_yaml ''
assert_fails "yaml rejects line with no :" convert_text_to_yaml 'just text'
assert_fails "yaml rejects missing key" convert_text_to_yaml ': 1'
assert_fails "yaml rejects unclosed double quote" convert_text_to_yaml 'a: "oops'
assert_fails "yaml rejects unclosed list" convert_text_to_yaml 'c: [1, 2'
assert_fails "yaml rejects tab indentation" convert_text_to_yaml $'a:\n\tb: 1'
assert_fails "yaml rejects dedent to an unknown level" convert_text_to_yaml $'a:\n    x: 1\n  y: 2'
assert_fails "yaml rejects duplicate key" convert_text_to_yaml $'a: 1\na: 2'
assert_fails "yaml rejects duplicate nested key" convert_text_to_yaml $'a:\n  b: 1\n  b: 2'

# --- YAML: Error Line Numbers ---
err=$(convert_text_to_yaml $'a: 1\nb: 2\nb: 3' 2>&1)
assert_eq "yaml reports the right line for duplicate key" "Duplicate key at line 3 : b" "$err"

err=$(convert_text_to_yaml $'a:\n  x: 1\n  x: 2' 2>&1)
assert_eq "yaml reports the right line for duplicate nested key" "Duplicate key at line 3 : a.x" "$err"
