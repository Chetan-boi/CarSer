# Decodes the predefined XML entities. Result is left in $REPLY (no subshell).
# NOTE: &amp; must be decoded last so "&amp;lt;" becomes "&lt;", not "<".
xml_unescape() {
  local s="$1" q='"' a="'"
  s="${s//&lt;/<}"
  s="${s//&gt;/>}"
  s="${s//&quot;/$q}"
  s="${s//&apos;/$a}"
  s="${s//&amp;/&}"
  REPLY="$s"
}

xml_parse() {
  typeset -gA DATA=()
  local -a parents=()
  local i=1
  local count=${#tokens}
  local tok next tag attr_name prefix full_key value

  if (( count == 0 )); then
    print -u2 "Empty XML input"
    return 1
  fi

  while (( i <= count )); do
    tok="${tokens[i]}"
    next="${tokens[i+1]}"

    # TODO: Handle <tag> and </tag>
    if [[ $tok == "<" ]]; then
      if [[ $next != NAME:* ]]; then
        print -u2 "Expected tag name at line ${token_lines[i]}"
        return 1
      fi
      tag="${next#NAME:}"
      parents+=("$tag")
      (( i+=2 ))

    # TODO: Attributes and text -> Value
    while (( i <= count )) && [[ ${tokens[i]} != ">" && ${tokens[i]} != "/>" ]]; do
      if [[ $tokens[i] != NAME:* ]]; then
        print -u2 "Expected attribute name at line ${token_lines[i]} : ${tokens[i]}"
        return 1
      fi
      attr_name="${tokens[i]#NAME:}"

      if (( i + 2 > count )) || [[ ${tokens[i+1]} != "=" || ${tokens[i+2]} != STR:* ]]; then
        print -u2 "Invalid attribute syntax at line ${token_lines[i]} : $attr_name"
        return 1
      fi

    # TODO: Build . joined key, store in data
    prefix="${(j:.:)parents}"
    full_key="$prefix.@$attr_name"

    if [[ -v DATA[$full_key] ]]; then
      print -u2 "Duplicate attribute at line ${token_lines[i]} : $full_key"
      return 1
    fi
    xml_unescape "${tokens[i+2]#STR:}"
    DATA[$full_key]="$REPLY"
    (( i += 3 ))
  done

  if (( i > count )); then
    print -u2 "Unclosed tag : $tag"
    return 1
  fi

  if [[ ${tokens[i]} == "/>" ]]; then
    parents[-1]=()
  fi
  (( i++ ))

  elif [[ $tok == "</" ]]; then
    if (( i + 2 > count )) || [[ $next != NAME:* || ${tokens[i+2]} != ">" ]]; then
      print -u2 "Invalid closing tag at line ${token_lines[i]}"
      return 1
    fi
    tag="${next#NAME:}"

    if (( ${#parents} == 0 )); then
      print -u2 "Unexpected closing tag at line ${token_lines[i]} : </$tag>"
      return 1
    fi

    if [[ ${parents[-1]} != "$tag" ]]; then
      print -u2 "Mismatched tag at line ${token_lines[i]} : expected ${parents[-1]}, got $tag"
      return 1
    fi

    parents[-1]=()
    (( i += 3 ))

  elif [[ $tok == TEXT:* ]]; then
    if (( ${#parents} == 0 )); then
      print -u2 "Text outside root tag at line ${token_lines[i]} : ${tok#TEXT:}"
      return 1
    fi

    value="${tok#TEXT:}"
    value="${value%"${value##*[![:space:]]}"}"
    full_key="${(j:.:)parents}"

    if [[ -v DATA[$full_key] ]]; then
      print -u2 "Duplicate key at line ${token_lines[i]} : $tok"
      return 1
    fi

    xml_unescape "$value"
    DATA[$full_key]="$REPLY"
    (( i++ ))

  else
    print -u2 "Unexpected token at line ${token_lines[i]} : $tok"
    return 1
  fi
  done

  if (( ${#parents} != 0 )); then
    print -u2 "Error, <${parents[-1]}> was never closed"
    return 1
  fi
}
