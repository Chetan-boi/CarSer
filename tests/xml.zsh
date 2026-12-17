source "$root/lib/xml/lexer.zsh"
source "$root/lib/xml/parser.zsh"

convert_text_to_xml() {
  typeset -gA DATA=()
  xml_lex "$1" && xml_parse
}

# --- XML ---
convert_text_to_xml '<a>1</a>'
assert_eq "xml reads a simple tag" "1" "$DATA[a]"

convert_text_to_xml '<server><port>8080</port></server>'
assert_eq "xml reads a nested tag" "8080" "$DATA[server.port]"

convert_text_to_xml '<server><host>x</host><port>1</port></server>'
assert_eq "xml reads first child tag" "x" "$DATA[server.host]"
assert_eq "xml reads second child tag" "1" "$DATA[server.port]"

convert_text_to_xml '<title>TCP Server</title>'
assert_eq "xml keeps spaces in text" "TCP Server" "$DATA[title]"

# --- XML: Nesting & Structure ---
convert_text_to_xml '<a><b><c>deep</c></b></a>'
assert_eq "xml reads deeply nested tags" "deep" "$DATA[a.b.c]"

convert_text_to_xml $'<server>\n  <host>localhost</host>\n  <port>8080</port>\n</server>'
assert_eq "xml handles multiline formatting" "localhost" "$DATA[server.host]"
assert_eq "xml reads second multiline child" "8080" "$DATA[server.port]"

convert_text_to_xml '<a/>'
assert_eq "xml handles self-closing tag" "" "$DATA[a]"

convert_text_to_xml '<root><a>1</a><b>2</b><c>3</c></root>'
assert_eq "xml reads multiple sibling tags" "3" "$DATA[root.c]"

# --- XML: Whitespace & Text ---
convert_text_to_xml '<a>   spaced   </a>'
assert_eq "xml trims outer whitespace in text" "spaced" "$DATA[a]"

convert_text_to_xml '<a   >1</a  >'
assert_eq "xml handles spaces inside tag brackets" "1" "$DATA[a]"

convert_text_to_xml $'\n\n<a>1</a>\n'
assert_eq "xml ignores leading and trailing newlines" "1" "$DATA[a]"

convert_text_to_xml '<msg>hello &amp; world</msg>'
assert_eq "xml unescapes &amp; entity" "hello & world" "$DATA[msg]"

convert_text_to_xml '<msg>&lt;tag&gt;</msg>'
assert_eq "xml unescapes &lt; and &gt; entities" "<tag>" "$DATA[msg]"

# --- XML: Comments & Declarations ---
convert_text_to_xml '<~--- comment ---><a>1<\a>'
assert_eq "xml skips leading comment" "1" "$DATA[a]"

convert_text_to_xml '<root><!-- inner --><a>1</a></root>'
assert_eq "xml skips inline comment" "1" "$DATA[root.a]"

convert_text_to_xml '<?xml version="1.0"?><a>1</a>'
assert_eq "xml skips xml declaration" "1" "$DATA[a]"

# --- XML: Errors ---
assert_fails "xml rejects empty input" convert_text_to_xml ''
assert_fails "xml rejects unclosed tag" convert_text_to_xml '<a>1'
assert_fails "xml rejects mismatched closing tag" convert_text_to_xml '<a>1</b>'
assert_fails "xml rejects unexpected closing tag" convert_text_to_xml '</a>'
assert_fails "xml rejects empty tag brackets" convert_text_to_xml '<>1</>'
assert_fails "xml rejects unclosed opening bracket" convert_text_to_xml '<a'
assert_fails "xml rejects unclosed comment" convert_text_to_xml '<!-- oops <a>1</a>'
assert_fails "xml rejects unclosed attribute quote" convert_text_to_xml '<a x="1></a>'
assert_fails "xml rejects bare text with no root tag" convert_text_to_xml 'just text'
assert_fails "xml rejects duplicate sibling key" convert_text_to_xml '<root><a>1</a><a>2</a></root>'

# --- XML: Error Line Numbers ---
err=$(convert_text_to_xml $'<a>\n  <b>1</b>\n</c>' 2>&1)
assert_eq "xml reports the right line for mismatched tag" "Mismatched tag at line 3 : expected a, got c" "$err"

err=$(convert_text_to_xml $'<a>\n  <b>1\n</a>' 2>&1)
assert_eq "xml reports the right line for unclosed tag" "Mismatched tag at line 3 : expected b, got a" "$err"
