#!/usr/bin/env zsh

root="${0:A:h:h}"
source "$root/tests/helpers.zsh"
source "$root/tests/toml.zsh"
source "$root/tests/json.zsh"
source "$root/tests/ini.zsh"
source "$root/tests/xml.zsh"
source "$root/tests/yaml.zsh"

print "\nPassed: $PASS | Failed: $FAIL"
(( FAIL == 0 ))
