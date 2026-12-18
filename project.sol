#!/usr/bin/env sol
# project.sol -- elfqar's Sol workflow.
#
# Usage:
#   fpr sol project.sol test
#   fpr sol project.sol pack OUT_REGISTRY_DIR   (fpr pkg pack elfqar VERSION elfqar.fpr)

unsafe program.

C = use "sol/lib/project".
Q = use "elfqar".

>! case args Unit of
    ["test"] -> _ = C.live ["fpr", "sol", "tests/test.sol"]; Unit
  | ["pack", out] -> _ = C.live ["fpr", "pkg", "pack", "elfqar", Q.version, "elfqar.fpr", "--min-fpr=0.24.0-dev", "--out={out}"]; Unit
  | _ -> print "Usage: fpr sol project.sol test | pack <registry dir>".
