#!/usr/bin/env zsh

assert-equals() {
  [[ -z "$3" ]] && echo-stderr "usage: assert-equals test_name expected actual" && return 1
  local test_name="$1"; shift
  local expected="$1"; shift
  local actual="$1"; shift

  if [[ "$expected" == "$actual" ]]; then
    echo "$test_name: PASS"
    return 0
  else
    echo "$test_name: $(echo-color red FAIL) (expected='$expected', actual='$actual')"
    return 1
  fi
}

test-debug-verbose-quiet() {
  local fails=0 test_name="$0"

  _DEBUG= _VERBOSE= _QUIET=
  _debug; assert-equals "$test_name: !D !V !Q: _debug" 1 $?; ((fails += $?))
  _verbose; assert-equals "$test_name: !D !V !Q: _verbose" 1 $?; ((fails += $?))
  _quiet; assert-equals "$test_name: !D !V !Q: _quiet" 1 $?; ((fails += $?))

  _DEBUG=1 _VERBOSE= _QUIET=
  _debug; assert-equals "$test_name:  D !V !Q: _debug" 0 $?; ((fails += $?))
  _verbose; assert-equals "$test_name:  D !V !Q: _verbose" 0 $?; ((fails += $?))
  _quiet; assert-equals "$test_name:  D !V !Q: _quiet" 1 $?; ((fails += $?))

  _DEBUG= _VERBOSE=1 _QUIET=
  _debug; assert-equals "$test_name: !D  V !Q: _debug" 1 $?; ((fails += $?))
  _verbose; assert-equals "$test_name: !D  V !Q: _verbose" 0 $?; ((fails += $?))
  _quiet; assert-equals "$test_name: !D  V !Q: _quiet" 1 $?; ((fails += $?))

  _DEBUG= _VERBOSE= _QUIET=1
  _debug; assert-equals "$test_name: !D !V  Q: _debug" 1 $?; ((fails += $?))
  _verbose; assert-equals "$test_name: !D !V  Q: _verbose" 1 $?; ((fails += $?))
  _quiet; assert-equals "$test_name: !D !V  Q: _quiet" 0 $?; ((fails += $?))

  # debug and verbose override quiet
  _DEBUG=1 _VERBOSE= _QUIET=1
  _debug; assert-equals "$test_name:  D !V  Q: _debug" 0 $?; ((fails += $?))
  _verbose; assert-equals "$test_name:  D !V  Q: _verbose" 0 $?; ((fails += $?))
  _quiet; assert-equals "$test_name:  D !V  Q: _quiet" 1 $?; ((fails += $?))

  _DEBUG= _VERBOSE=1 _QUIET=1
  _debug; assert-equals "$test_name: !D  V  Q: _debug" 1 $?; ((fails += $?))
  _verbose; assert-equals "$test_name: !D  V  Q: _verbose" 0 $?; ((fails += $?))
  _quiet; assert-equals "$test_name: !D  V  Q: _quiet" 1 $?; ((fails += $?))

  ((fails == 0))
}
# test-debug-verbose-quiet


test-substring-functions() {
  local fails=0 test_name="$0"
  local text fn

  text="0123456789"
  assert-equals "$test_name: substring(t,7)," "789" "$(substring "$text" 7)"; ((fails += $?))
  assert-equals "$test_name: substring(t,0,3)" "012" "$(substring "$text" 0 3)"; ((fails += $?))
  assert-equals "$test_name: substring(7)<<<t," "789" "$(substring 7 <<< "$text")"; ((fails += $?))
  assert-equals "$test_name: substring(0,3)<<<t" "012" "$(substring 0 3 <<< "$text")"; ((fails += $?))

  text="01_23_45.67.89"
  fn='substring-before-first'
  assert-equals "$test_name: $fn(t,_)" "01" "$($fn "$text" '_')"; ((fails += $?))
  assert-equals "$test_name: $fn(_)<<<t," "01" "$($fn '_' <<< "$text")"; ((fails += $?))
  fn='substring-before-last'
  assert-equals "$test_name: $fn(t,_)" "01_23" "$($fn "$text" '_')"; ((fails += $?))
  assert-equals "$test_name: $fn(_)<<<t," "01_23" "$($fn '_' <<< "$text")"; ((fails += $?))
  fn='substring-after-first'
  assert-equals "$test_name: $fn(t,.)" "67.89" "$($fn "$text" '.')"; ((fails += $?))
  assert-equals "$test_name: $fn(.)<<<t," "67.89" "$($fn '.' <<< "$text")"; ((fails += $?))
  fn='substring-after-last'
  assert-equals "$test_name: $fn(t,.)" "89" "$($fn "$text" '.')"; ((fails += $?))
  assert-equals "$test_name: $fn(.)<<<t," "89" "$($fn '.' <<< "$text")"; ((fails += $?))

  ((fails == 0))
}
# test-substring-functions