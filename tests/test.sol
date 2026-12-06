# elfqar tests: archives, import stubs and export tables for the fixtures in
# tests/fixtures, checked by SHA-256. The archive hashes are the ones the QOS
# tools wrote before elfqar existed (qos tools/qa-pack.sol at 0121251).
#   fpr sol tests/test.sol          (or: fpr sol project.sol test)
unsafe program.
Io = use "../solio".
Qar = use "../qar".
Asm = use "../asm".
Elf = use "../elf".
O = use "std/option".
dir = "tests/fixtures".
at name = Io.readFile "{dir}/{name}".
hash b = Hex.encode (Sha256.bytes b).
textHash t = hash (unwrap (Utf8.encode t)).
archive manifest elf moved imports = Qar.write Io.io (readPath "{dir}/{manifest}") (at elf)
  {relocatable = moved != "", moved = (if moved == "" then O.None else O.Some (at moved)), delta = 268435456, imports = imports, extra = ""}.
report good label detail =
  _ = print (if good then "ok   {label}" else "FAIL {label}: {detail}");
  if good then 0 else 1.
check label result want = case result of
    Ok got -> report (got == want) label got
  | Err why -> report (want == "refused") label why.
qa label manifest elf moved imports want = check label (case archive manifest elf moved imports of Ok b -> Ok (hash b) | Err e -> Err e) want.
asm label result want = check label (case result of Ok t -> Ok (textHash t) | Err e -> Err e) want.
failures = List.fold (fn n x -> n + x) 0 [
  qa "rv64 plugin archive" "plug.toml" "plug64.0.elf" "plug64.0x10000000.elf" True "64fd7cd8e446943167069f5e474290605bd2d0ecc195f844f08e783184db922e",
  qa "rv64 process archive" "proc.toml" "proc64.0.elf" "proc64.0x10000000.elf" False "7d9553b4432f5d63f28ee55487b71f21fd8319545da42bff614886956c2e7552",
  qa "rv32 process archive" "proc.toml" "proc32.0.elf" "proc32.0x10000000.elf" False "bc55247bb03afaabdd5a974fcf1775da83728d52b11b71e2b7c346020f4b71ff",
  qa "rv32 fixed archive" "proc.toml" "proc32.0.elf" "" False "2a39c2efeade226561b5da8ae2380cee17e8bfefd826365c05b3a1c0048d69ad",
  qa "links that differ in size" "proc.toml" "proc64.0.elf" "proc32.0x10000000.elf" False "refused",
  asm "rv64 import stubs" (Asm.importStubs Io.io "rv64" (at "plug64.o")) "9e33eec81019312505bfd9a8a0edf4d81dd97f7c364d91bbb2bb697a2ad52e27",
  asm "rv64 export table" (Asm.exportTable Io.io (at "proc64.0.elf")) "f9f73f5128b7a2eba3914571ebb40f5e88473823a28c712ab6910f28791a1800",
  asm "rv32 export table" (Asm.exportTable Io.io (at "proc32.0.elf")) "f9f73f5128b7a2eba3914571ebb40f5e88473823a28c712ab6910f28791a1800",
  check "rv32 architecture" (Elf.architecture Io.io (at "proc32.0.elf")) "riscv32",
  check "rv64 architecture" (Elf.architecture Io.io (at "plug64.0.elf")) "riscv64"].
>! if failures == 0 then print "all elfqar tests passed" else error "{failures} elfqar test(s) failed".
