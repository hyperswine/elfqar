# solio.sol -- elfqar's byte primitives over Sol Bytes, with the host helpers
# (SHA-256, zero fill, byte differences) written in Sol, plus file helpers.
#   Io = use "elfqar/solio".
#   elf = Io.readFile "app.elf"
#   Qar.write Io.io manifest elf opts
zeros : unsafe Int -> Bytes .
zeros n = if n == 0 then Bytes.empty Unit else if n == 1 then unwrap (Bytes.fromList [0]) else
  half = zeros (n / 2); Bytes.concat [half,half,zeros (n % 2)].
slice b o n = unwrap (Bytes.slice o n b).
endName : unsafe Bytes -> Int -> Int .
endName b pos = if pos >= Bytes.len b then 0 - 1 else if unwrap (Bytes.at pos b) == 0 then pos else endName b (pos + 1).
# Equal 4 KiB chunks are skipped whole; unequal ones are narrowed to 64-byte
# runs and then bytes, so mostly-equal images cost about one pass.
bytesDiff a b off n = List.filter (fn i -> unwrap (Bytes.at i a) != unwrap (Bytes.at i b)) (if n <= 0 then [] else List.range off (off + n - 1)).
runs : unsafe Bytes -> Bytes -> Int -> Int -> Int -> (Bytes -> Bytes -> Int -> Int -> List Int) -> List Int .
runs a b off n step inner = if n <= 0 then [] else
  size = if n < step then n else step;
  here = if slice a off size == slice b off size then [] else inner a b off size;
  here + runs a b (off + size) (n - size) step inner.
differences : unsafe Bytes -> Bytes -> List Int .
differences a b = runs a b 0 (Bytes.len a) 4096 (fn x y o n -> runs x y o n 64 bytesDiff).
io : unsafe { len : Bytes -> Int, at : Bytes -> Int -> Int, slice : Bytes -> Int -> Int -> Bytes, concat : List Bytes -> Bytes, text : String -> Bytes, str : Bytes -> Int -> Int -> String, nul : Bytes -> Int -> Int, u32le : Int -> Bytes, zeros : Int -> Bytes, sha256 : Bytes -> String, differences : Bytes -> Bytes -> List Int } .
io = {
  len = fn b -> Bytes.len b,
  at = fn b o -> unwrap (Bytes.at o b),
  slice = fn b o n -> slice b o n,
  concat = fn xs -> Bytes.concat xs,
  text = fn t -> unwrap (Utf8.encode t),
  str = fn b o n -> unwrap (Utf8.decode (slice b o n)),
  nul = fn b o -> endName b o,
  u32le = fn n -> unwrap (Bytes.fromList [n % 256, n / 256 % 256, n / 65536 % 256, n / 16777216]),
  zeros = fn n -> zeros n,
  sha256 = fn b -> Hex.encode (Sha256.bytes b),
  differences = fn a b -> differences a b }.
readFile path =
  r = unwrap (Stream.openRead path 65536);
  (chunks,next) = Stream.foldChunks (fn xs b -> b :: xs) [] r;
  _ = unwrap (Stream.closeRead next);
  Bytes.concat (List.rev (unwrap chunks)).
