(*
 * Copyright 2026 Elias GAUTHIER <gauthierelias@pm.me>
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *)

type gate =
  | H of int
  | X of int
  | Y of int
  | Z of int
  | Rx of int * float
  | Ry of int * float
  | Rz of int * float
  | Cnot of int * int
  | Measure of int

(* Gates are stored in reverse order so that appending is O(1). *)
type t = { n_qubits : int; rev_gates : gate list }

let create n =
  if n < 0 then invalid_arg "Number of qubits must be non-negative";
  { n_qubits = n; rev_gates = [] }

let n_qubits c = c.n_qubits

let gates c = List.rev c.rev_gates

let check_qubit c q =
  if q < 0 || q >= c.n_qubits then
    invalid_arg (Printf.sprintf "Qubit %d out of bounds [0, %d)" q c.n_qubits)

let add c g = { c with rev_gates = g :: c.rev_gates }

let single make q c = check_qubit c q; add c (make q)

let h = single (fun q -> H q)
let x = single (fun q -> X q)
let y = single (fun q -> Y q)
let z = single (fun q -> Z q)
let measure = single (fun q -> Measure q)

let rx q theta = single (fun q -> Rx (q, theta)) q
let ry q theta = single (fun q -> Ry (q, theta)) q
let rz q theta = single (fun q -> Rz (q, theta)) q

let cnot control target c =
  check_qubit c control;
  check_qubit c target;
  if control = target then
    invalid_arg "CNOT control and target must be different qubits";
  add c (Cnot (control, target))

let run c =
  let reg = Register.allocate c.n_qubits in
  let bits = Array.make c.n_qubits 0 in
  List.iter
    (function
      | H q -> Gate.h reg q
      | X q -> Gate.x reg q
      | Y q -> Gate.y reg q
      | Z q -> Gate.z reg q
      | Rx (q, t) -> Gate.rx reg q t
      | Ry (q, t) -> Gate.ry reg q t
      | Rz (q, t) -> Gate.rz reg q t
      | Cnot (ctl, tgt) -> Gate.cnot reg ctl tgt
      | Measure q -> bits.(q) <- Measurement.measure_result reg q)
    (gates c);
  (reg, bits)

let qasm_of_gate = function
  | H q -> Printf.sprintf "h q[%d];" q
  | X q -> Printf.sprintf "x q[%d];" q
  | Y q -> Printf.sprintf "y q[%d];" q
  | Z q -> Printf.sprintf "z q[%d];" q
  | Rx (q, t) -> Printf.sprintf "rx(%.17g) q[%d];" t q
  | Ry (q, t) -> Printf.sprintf "ry(%.17g) q[%d];" t q
  | Rz (q, t) -> Printf.sprintf "rz(%.17g) q[%d];" t q
  | Cnot (ctl, tgt) -> Printf.sprintf "cx q[%d],q[%d];" ctl tgt
  | Measure q -> Printf.sprintf "measure q[%d] -> c[%d];" q q

let to_qasm c =
  let gs = gates c in
  let has_measure = List.exists (function Measure _ -> true | _ -> false) gs in
  let buf = Buffer.create 256 in
  let line s = Buffer.add_string buf s; Buffer.add_char buf '\n' in
  line "OPENQASM 2.0;";
  line "include \"qelib1.inc\";";
  line (Printf.sprintf "qreg q[%d];" c.n_qubits);
  if has_measure then line (Printf.sprintf "creg c[%d];" c.n_qubits);
  List.iter (fun g -> line (qasm_of_gate g)) gs;
  Buffer.contents buf
