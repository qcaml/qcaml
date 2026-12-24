# <img src="https://github.com/elias-utf8/qcaml/blob/main/assets/images/qcaml_banner.png" alt="QCaml logo" width="220"/>

[![License](https://img.shields.io/badge/License-Apache%202.0-3c60b1.svg?logo=opensourceinitiative&logoColor=white&style=flat-square)](https://github.com/elias-utf8/qcaml/blob/main/LICENSE)
[![OCaml](https://img.shields.io/badge/OCaml-5.2-ec6813.svg?style=flat-square&logo=ocaml&logoColor=white)](https://ocaml.org/)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/elias-utf8/qcaml/test.yml?branch=main&style=flat-square&logo=github&label=tests)
![GitHub Release](https://img.shields.io/github/v/release/qcaml/qcaml?style=flat-square&logo=gitlfs&logoColor=white)

**QCaml** for Quantum (O)Caml is a lightweight library to experiment with quantum states, gates and simulating quantum algorithms.

It provides n-qubit registers, quantum gates (Pauli, Hadamard, rotations, CNOT), measurement with state collapse, and interactive Bloch sphere visualization.

## Installation
### Prerequisites
You need the [opam](https://opam.ocaml.org/) package manager to install the OCaml build tools.
```sh
$ sudo apt install opam   # debian/ubuntu
$ opam init
$ opam switch create 5.2.0
$ eval $(opam env)
$ opam install dune odoc alcotest bisect_ppx raylib
```
### Install from OPAM (recommended)
QCaml is now available on the official OPAM repository, so you can install it directly via `opam`:
```sh
$ opam install qcaml
```
### Develop locally
If you want to work on QCaml locally (for development, testing, or contributing), you can still clone and build the repository manually.

The following will clone the repository, build QCaml and install it into your opam.
```sh
$ git clone https://github.com/elias-utf8/qcaml.git
$ cd qcaml/
$ make
$ opam install .
```

## Create your first quantum program with QCaml
Now that QCaml is installed on your system you can create your first quantum program.

Try this simple example by running `dune exec examples/superposition.exe` to visualize a qubit in superposition on the Bloch sphere.

```ocaml
(* examples/superposition.ml *)
open Quantum
let () =
  let reg = Register.allocate 1 in  (* allocate a 1-qubit register in |0⟩ *)
  Register.display_qubit reg 0;     (* print state before transformation *)
  Gate.h reg 0;                     (* apply Hadamard: |0⟩ -> |+⟩ *)
  Register.display_qubit reg 0;     (* print state after superposition *)
  Visualization.plot_bloch reg 0 () (* display qubit 0 on the Bloch sphere *)
```

<table>
  <tr>
    <td>
      The first thing to do is to open the <code>Quantum</code> module, which gives access to all of QCaml's features. Then we allocate a register of 1 qubit with <code>Register.allocate 1</code>, this register is initialized in the $|0\rangle$ state.
      <br>We call <code>Register.display_qubit reg 0</code> to print the qubit's state vector before any transformation.
      <br>Next we apply an Hadamard gate on the first qubit with <code>Gate.h reg 0</code>, which creates an equal superposition: the qubit goes from $|0\rangle$ to $|+\rangle = \frac{|0\rangle + |1\rangle}{\sqrt{2}}$. A second <code>display_qubit</code> call lets us see the new amplitudes.
      <br>Finally, <code>Visualization.plot_bloch reg 0 ()</code> opens an interactive Bloch sphere window showing where the qubit sits on the sphere reflecting the equal superposition.
      <br><br>
      We could then measure the qubit so that it collapses into a state of 0 or 1 with <code>Measurement.measure reg 0;</code>
    </td>
    <td>
      <img src="https://github.com/qcaml/qcaml/blob/main/assets/images/bloch.png" alt="Bloch Sphere" width="1000">
    </td>
  </tr>
</table>

## Build a circuit
Circuits are immutable values built with a pipeline. They can be simulated with `Circuit.run` or exported to OpenQASM 2.0 (e.g. to run them with Qiskit). Try `dune exec examples/bell_circuit.exe`.

```ocaml
open Quantum
let () =
  let bell =
    Circuit.create 2
    |> Circuit.h 0
    |> Circuit.cnot 0 1
    |> Circuit.measure 0
    |> Circuit.measure 1
  in
  let _reg, bits = Circuit.run bell in        (* final register + classical bits *)
  Printf.printf "c = %d%d\n" bits.(1) bits.(0);
  print_string (Circuit.to_qasm bell)          (* OpenQASM 2.0 program *)
```

## Features

<table>
  <thead>
    <tr>
      <th width="35%">Feature</th>
      <th width="20%">Status</th>
      <th width="45%">Description</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Qubit Initialization</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Single and multi-qubit state initialization with arbitrary amplitudes</td>
    </tr>
    <tr>
      <td><strong>Basic Quantum Gates</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Implementation of fundamental gates (Hadamard, Pauli-X/Y/Z)</td>
    </tr>
    <tr>
      <td><strong>Rotation Gates</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Rx, Ry, Rz with arbitrary angle rotations</td>
    </tr>
    <tr>
      <td><strong>Multi-Qubit Operations</strong></td>
      <td><span>✓ Completed</span></td>
      <td>N-qubit registers with CNOT entangling gate</td>
    </tr>
    <tr>
      <td><strong>Quantum Measurements</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Computational basis measurements with state collapse, returning the measured bit</td>
    </tr>
    <tr>
      <td><strong>Bloch sphere visualization</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Visualization of qubit states on the Bloch sphere</td>
    </tr>
    <tr>
      <td><strong>Circuit Builder</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Immutable pipeline API to build circuits and simulate them with <code>Circuit.run</code></td>
    </tr>
    <tr>
      <td><strong>OpenQASM Export</strong></td>
      <td><span>✓ Completed</span></td>
      <td>Export circuits to OpenQASM 2.0 with <code>Circuit.to_qasm</code> (Qiskit compatible)</td>
    </tr>
    <tr>
      <td><strong>Additional Gates</strong></td>
      <td><span>○ Planned</span></td>
      <td>S, T, CZ, SWAP, Toffoli and controlled phase gates</td>
    </tr>
    <tr>
      <td><strong>Multi-shot Execution</strong></td>
      <td><span>○ Planned</span></td>
      <td>Run a circuit many times and get a histogram of measurement results</td>
    </tr>
    <tr>
      <td><strong>Circuit Inverse</strong></td>
      <td><span>○ Planned</span></td>
      <td>Compute the adjoint of a circuit (for Grover, phase estimation, uncomputation)</td>
    </tr>
  </tbody>
</table>

## Documentation
<p>

   API Reference: Generated documentation at `_build/default/_doc/_html/index.html` (after running dune build @doc) or see [online documentation](https://qcaml.github.io/qcaml/) )
</p>

## Acknowledgements
Quantum Computing Course – Math and Theory for Beginners : https://youtu.be/tsbCSkvHhMo?si=XTbz10_b1v1aAS-3

## Citation
If you use QCaml in your work, please cite with [CITATION.cff](https://github.com/qcaml/qcaml/blob/readme/CITATION.cff) :<br>
`Gauthier, E. (2026). QCaml (Version 1.1.0) [Computer software]. https://github.com/qcaml/qcaml`

## License
[Apache License 2.0](https://github.com/qcaml/qcaml/blob/main/LICENSE)
