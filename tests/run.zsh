#!/usr/bin/env zsh

root="${0:A:h:h}"
source "$root/tests/helpers.zsh"
source "$root/tests/toml.zsh"
source "$root/tests/json.zsh"

print "\nPassed: $PASS | Failed: $FAIL"
(( FAIL == 0 ))
