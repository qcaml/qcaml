open Quantum

let float_eq = Alcotest.(check (float 0.0001))

let bell () = Circuit.create 2 |> Circuit.h 0 |> Circuit.cnot 0 1

let raises name f =
  match f () with
  | _ -> Alcotest.fail (name ^ ": expected Invalid_argument")
  | exception Invalid_argument _ -> ()

let test_validation () =
  raises "negative size" (fun () -> Circuit.create (-1));
  raises "out of bounds" (fun () -> Circuit.create 2 |> Circuit.h 2);
  raises "negative index" (fun () -> Circuit.create 2 |> Circuit.x (-1));
  raises "cnot same qubit" (fun () -> Circuit.create 2 |> Circuit.cnot 0 0);
  raises "cnot out of bounds" (fun () -> Circuit.create 2 |> Circuit.cnot 0 5)

let test_gates_order () =
  let base = Circuit.create 2 |> Circuit.h 0 in
  let c = base |> Circuit.cnot 0 1 |> Circuit.measure 1 in
  Alcotest.(check int) "n_qubits" 2 (Circuit.n_qubits c);
  Alcotest.(check bool) "order" true
    (Circuit.gates c = Circuit.[ H 0; Cnot (0, 1); Measure 1 ]);
  Alcotest.(check bool) "immutable" true (Circuit.gates base = Circuit.[ H 0 ])

let test_run_bell () =
  let reg, bits = Circuit.run (bell ()) in
  let s = 1.0 /. sqrt 2.0 in
  float_eq "|00⟩" s (Register.get_amplitude reg 0).re;
  float_eq "|01⟩" 0.0 (Complex.cmod (Register.get_amplitude reg 1));
  float_eq "|10⟩" 0.0 (Complex.cmod (Register.get_amplitude reg 2));
  float_eq "|11⟩" s (Register.get_amplitude reg 3).re;
  Alcotest.(check (array int)) "no measurement" [| 0; 0 |] bits

let test_run_bell_measured () =
  let c = bell () |> Circuit.measure 0 |> Circuit.measure 1 in
  for _ = 1 to 20 do
    let _, bits = Circuit.run c in
    Alcotest.(check int) "correlated" bits.(0) bits.(1)
  done

let test_run_matches_gates () =
  let c =
    Circuit.create 2 |> Circuit.rx 0 0.3 |> Circuit.ry 1 1.1 |> Circuit.cnot 1 0
    |> Circuit.rz 0 0.7 |> Circuit.y 1 |> Circuit.z 0 |> Circuit.x 1
  in
  let reg, _ = Circuit.run c in
  let ref_reg = Register.allocate 2 in
  Gate.rx ref_reg 0 0.3; Gate.ry ref_reg 1 1.1; Gate.cnot ref_reg 1 0;
  Gate.rz ref_reg 0 0.7; Gate.y ref_reg 1; Gate.z ref_reg 0; Gate.x ref_reg 1;
  for i = 0 to 3 do
    let a = Register.get_amplitude reg i and b = Register.get_amplitude ref_reg i in
    float_eq "re" b.re a.re;
    float_eq "im" b.im a.im
  done

let test_measure_one () =
  let _, bits = Circuit.run (Circuit.create 1 |> Circuit.x 0 |> Circuit.measure 0) in
  Alcotest.(check int) "measured 1" 1 bits.(0);
  let reg = Register.allocate 1 in
  Gate.x reg 0;
  Alcotest.(check int) "measure_result" 1 (Measurement.measure_result reg 0)

let test_qasm () =
  let c = bell () |> Circuit.rx 0 1.5 |> Circuit.measure 0 |> Circuit.measure 1 in
  Alcotest.(check string) "bell qasm"
    "OPENQASM 2.0;\n\
     include \"qelib1.inc\";\n\
     qreg q[2];\n\
     creg c[2];\n\
     h q[0];\n\
     cx q[0],q[1];\n\
     rx(1.5) q[0];\n\
     measure q[0] -> c[0];\n\
     measure q[1] -> c[1];\n"
    (Circuit.to_qasm c);
  Alcotest.(check string) "no creg without measure"
    "OPENQASM 2.0;\ninclude \"qelib1.inc\";\nqreg q[1];\nh q[0];\n"
    (Circuit.to_qasm (Circuit.create 1 |> Circuit.h 0))

let () =
  Alcotest.run "Circuit"
    [
      ( "builder",
        [
          Alcotest.test_case "validation" `Quick test_validation;
          Alcotest.test_case "gates order" `Quick test_gates_order;
        ] );
      ( "run",
        [
          Alcotest.test_case "bell" `Quick test_run_bell;
          Alcotest.test_case "bell measured" `Quick test_run_bell_measured;
          Alcotest.test_case "matches Gate" `Quick test_run_matches_gates;
          Alcotest.test_case "measure one" `Quick test_measure_one;
        ] );
      ("qasm", [ Alcotest.test_case "export" `Quick test_qasm ]);
    ]
