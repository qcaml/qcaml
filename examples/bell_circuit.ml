(* Bell state built with the circuit builder *)
open Quantum

let () =
  let bell =
    Circuit.create 2
    |> Circuit.h 0
    |> Circuit.cnot 0 1
    |> Circuit.measure 0
    |> Circuit.measure 1
  in

  print_string (Circuit.to_qasm bell);

  let _, bits = Circuit.run bell in
  Printf.printf "\nMeasured: c[0]=%d c[1]=%d\n" bits.(0) bits.(1)