(**
  @author       Elias GAUTHIER
  file :        circuit.mli
  date :        2026-12-24
  license :     Apache-2.0
  description : Immutable quantum circuit builder, simulation and OpenQASM 2.0 export.

  Circuits are built with a pipeline:
  {[
    let bell =
      Circuit.create 2
      |> Circuit.h 0
      |> Circuit.cnot 0 1
      |> Circuit.measure 0
      |> Circuit.measure 1

    let reg, bits = Circuit.run bell
  ]}
*)

(** Instructions of a circuit. Qubit indices are 0-based. *)
type gate =
  | H of int
  | X of int
  | Y of int
  | Z of int
  | Rx of int * float  (** target, angle in radians *)
  | Ry of int * float  (** target, angle in radians *)
  | Rz of int * float  (** target, angle in radians *)
  | Cnot of int * int  (** control, target *)
  | Measure of int     (** measures qubit [i] into classical bit [i] *)

(** An immutable quantum circuit. *)
type t

(** Create an empty circuit on [n] qubits.
    Raises [Invalid_argument] if [n < 0] *)
val create : int -> t

(** Number of qubits of the circuit. *)
val n_qubits : t -> int

(** Instructions of the circuit, in application order. *)
val gates : t -> gate list

(** {2 Builders}
    Each builder returns a new circuit with the instruction appended.
    Raises [Invalid_argument] if a qubit index is out of [\[0, n)] *)

val h : int -> t -> t
val x : int -> t -> t
val y : int -> t -> t
val z : int -> t -> t

(** [rx target theta c] *)
val rx : int -> float -> t -> t

(** [ry target theta c] *)
val ry : int -> float -> t -> t

(** [rz target theta c] *)
val rz : int -> float -> t -> t

(** [cnot control target c]
    Raises [Invalid_argument] if [control = target] *)
val cnot : int -> int -> t -> t

(** [measure target c] measures qubit [target] into classical bit [target]. *)
val measure : int -> t -> t

(** {2 Execution and export} *)

(** Simulate the circuit on a fresh register initialized to |0...0⟩.
    @return the final register and the classical bits: [bits.(i)] is the
    result of the last measurement of qubit [i] (0 if never measured). *)
val run : t -> Register.qreg * int array

(** Export the circuit as an OpenQASM 2.0 program. *)
val to_qasm : t -> string
