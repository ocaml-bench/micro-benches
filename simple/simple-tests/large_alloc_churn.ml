(* Replaces, one at a time, the members of a ring of live arrays and Bigarrays
   that are all too large for the runtime's size-classed pools. Since OCaml 5
   each such block is its own malloc, freed when swept, and Bigarray data is
   always malloc'd, so this stresses the C allocator's large-block path
   (mmap thresholds, heap trimming) rather than the GC. *)

let iterations = try int_of_string Sys.argv.(1) with _ -> 2_500_000

let ring = 256

let () =
  let blocks = Array.make ring [||] in
  let bigarrays =
    Array.make ring (Bigarray.Array1.create Bigarray.float64 Bigarray.c_layout 1)
  in
  let rng = Random.State.make [| 42 |] in
  let sum = ref 0. in
  for i = 0 to iterations - 1 do
    let j = i land (ring - 1) in
    blocks.(j) <- Array.make (200 + Random.State.int rng 20_000) (float i);
    if i land 7 = 0 then begin
      let ba =
        Bigarray.Array1.create Bigarray.float64 Bigarray.c_layout
          (1024 + Random.State.int rng 200_000)
      in
      Bigarray.Array1.fill ba 1.0;
      bigarrays.(j) <- ba
    end;
    sum := !sum +. blocks.(j).(0)
  done;
  Printf.printf "%.0f\n" !sum
