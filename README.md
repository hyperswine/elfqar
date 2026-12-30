# elfqar

ELF reading, relocation rules, QOS link assembly and QAR2 archive writing, in
one FP-RISC implementation that both compiled programs and Sol scripts use.

It reads ELF32 and ELF64 in either byte order (x86-64, AArch64, RV64, RV32),
flattens the loadable segments into one image, collects the address words a
loader must relocate from an `--emit-relocs` link (and checks them against a
second link at another base), writes the import stubs and export tables QOS
plugins link against, and writes QAR2 app archives.

The library never touches files or the host. Every function takes `io`, a
record of byte primitives for the caller's byte type, so the same code runs on
Sol `Bytes` and on compiled-program `String`s. The three slow host helpers
(SHA-256, zero fill, image differences) are passed in.

## Quickstart

Add it to an FP-RISC project (fpr 0.24.0-dev or newer; elfqar 0.1.0 works with 0.18.0 to 0.23.0):

```sh
fpr pkg add elfqar        # writes fpr-pkg.lock, installs into .fpr/deps/elfqar
fpr pkg install           # in a fresh clone: fetch what fpr-pkg.lock pins
```

From a Sol script:

```
unsafe program.
Io = use "elfqar/solio".
Qar = use "elfqar/qar".
Asm = use "elfqar/asm".
O = use "std/option".

elf = Io.readFile "build/app.elf".
moved = Io.readFile "build/app.moved.elf".
opts = {relocatable = True, moved = O.Some moved, delta = 268435456, imports = False, extra = ""}.
>! case Qar.write Io.io (readPath "app.toml") elf opts of
    Ok archive -> _ = writePath "build/exports.s" (unwrap (Asm.exportTable Io.io elf));
      print "app.qa would be {Bytes.len archive} bytes"
  | Err why -> error why.
```

From a compiled program, give `elfqar/strio` your host's helpers:

```
StrIo = use "elfqar/strio".
Qar = use "elfqar/qar".
io : unsafe Unit -> { ... } .
io u = StrIo.io Host.sha256 Host.zeros Host.differences.
-- Qar.write (io Unit) manifest elf opts
```

where `sha256 : String -> String` is the hex digest, `zeros : Int -> String`
is that many zero bytes and `differences : String -> String -> List Int` is
the ascending offsets where two equal-length strings differ.

## Modules

| module | what |
|---|---|
| `elfqar` | entry: the version and the API notes below |
| `elfqar/elf` | `ident`, `architecture`, `segments`, `flatten`, `sections`, `symbols`, `symbolsWhere` |
| `elfqar/reloc` | `rules` (absolute relocation per machine), `offsets`, `checkMoved` |
| `elfqar/asm` | `importStubs io arch object`, `exportTable io elf`, `importRows` |
| `elfqar/qar` | `write io manifest elf {relocatable, moved, delta, imports, extra}` |
| `elfqar/strio` | `io sha256 zeros differences` for `String` bytes |
| `elfqar/solio` | `io` and `readFile` for Sol `Bytes` |

`write` options: `relocatable` adds a RELOC section, `moved` is the same
program linked `delta` bytes higher (checked word by word), `imports` adds the
plugin IMPORT section, and `extra` is LOAD lines written after `sha`
(`nativeabi 24\n`, for example). Errors are `Err "elfqar: ..."`.

## Tests

```sh
fpr sol project.sol test
```

The fixtures in `tests/fixtures` are rebuilt from `tests/fixtures/src` with a
RISC-V GCC (`riscv64-unknown-elf-gcc`, `-ld -m elf64lriscv` or `elf32lriscv`).
The archive hashes match what the QOS tools wrote before elfqar.

## Scripting

Scripts around this project (build, test, release and other tooling) are written in [Sol](https://github.com/hyperswine/fprisc), the scripting language of the FP-RISC toolchain, and run with `sol script.sol`. Write new scripts in Sol only: no new Bash or Python scripts.

## Licence

MIT, see LICENSE.
