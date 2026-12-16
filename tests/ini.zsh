source "$root/lib/ini/lexer.zsh"
source "$root/lib/ini/parser.zsh"

convert_text_to_ini() {
  typeset -gA DATA=()
  ini_lex "$1" && ini_parse
}

# --- INI ---
convert_text_to_ini $'[server]\nport = 8080'
assert_eq "init key in a section" "8080" "$DATA[server.port]"

convert_text_to_ini 'name = car'
assert_eq "ini key with no section" "car" "$DATA[name]"

convert_text_to_ini $'[server]\nhost = localhost\nport = 8080'
assert_eq "ini first key in a section" "localhost" "$DATA[server.host]"
assert_eq "ini second key in a section" "8080" "$DATA[server.port]"

convert_text_to_ini $'[a]\nx = 1\b[b]\ny = 2'
assert_eq "ini key in first section" "1" "$DATA[a.x]"
assert_eq "ini reads key in second section" "2" "$DATA[b.y]"

convert_text_to_ini 'name = "car"'
assert_eq "ini strips quotes" "car" "$DATA[name]"

convert_text_to_ini 'title = "TCP Server"'
assert_eq "ini keeps spaces inside quotes" "TCP Server" "$DATA[title]"

convert_text_to_ini 'port: 8080'
assert_eq "ini reads key with colon" "8080" "$DATA[port]"

# --- INI: Errors ---
convert_text_to_ini 'key ='
assert_fails "ini reads an empty value" "" "$DATA[key]"
assert_fails "ini rejects empty input" convert_text_to_ini ''
assert_fails "ini rejects unclosed section" convert_text_to_ini '[server'
assert_fails "ini rejects line with no =" convert_text_to_ini 'port 8080'
assert_fails "ini rejects missing key" convert_text_to_ini '= 8080'
assert_fails "ini rejects unclosed quote" convert_text_to_ini 'name = "car'
assert_fails "ini rejects duplicate key" convert_text_to_ini $'[a]\nx = 1\nx = 2'
assert_fails "ini rejects duplicate section" convert_text_to_ini $'[a]\nx = 1\n[a]\ny = 2'

# --- INI: Comments ---
convert_text_to_ini $'; comment\nport = 8080'
assert_eq "ini skips ; comments" "8080" "$DATA[port]"

convert_text_to_ini $'# comment\nport = 8080'
assert_eq "ini skips # comments" "8080" "$DATA[port]"

convert_text_to_ini 'port = 8080 ; default'
assert_eq "ini strips inline comments" "8080" "$DATA[port]"

convert_text_to_ini 'msg = "a;b"'
assert_eq "ini keeps ; inside quotes" "a;b" "$DATA[msg]"

# --- INI: Whitespace & Layout ---
convert_text_to_ini 'port   = 8080'
assert_eq "ini handles spaces around =" "8080" "$DATA[port]"

convert_text_to_ini $'[a]\nx = 1\n\n\n[b]\ny = 2'
assert_eq "ini handles blank lines between sections" "2" "$DATA[b.y]"

convert_text_to_ini $'[a]\n    x = 1'
assert_eq "ini handles indented keys" "1" "$DATA[a.x]"

convert_text_to_ini $'[my server]\nport = 8080'
assert_eq "ini handles spaces in section name" "8080" "$DATA[my server.port]"

# --- INI: Error Line Numbers ---
err=$(convert_text_to_ini $'[a]\nx = 1\nx = 2' 2>&1)
assert_eq "ini reports the right line for duplicate key" "Duplicate key at line 3 : a.x" "$err"
