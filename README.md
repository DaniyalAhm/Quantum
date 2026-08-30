# Quantum
# Quantum Simulation in OCaml

A small quantum-mechanics simulation project written in OCaml.

The goal of this project is not simply to use an existing quantum-computing library. Instead, the project implements the mathematics directly in order to learn:

* OCaml
* complex numbers
* linear algebra
* quantum states
* normalization
* the Born rule
* quantum measurement
* Monte Carlo simulation

The project currently focuses on a **single qubit**.

---

## 1. Quantum States

A single qubit is represented by a state vector

$$
|\psi\rangle
=
\alpha|0\rangle+\beta|1\rangle
$$

or equivalently

$$
|\psi\rangle
=
\begin{pmatrix}
\alpha\\
\beta
\end{pmatrix}
$$

where

$$
\alpha,\beta\in\mathbb C.
$$

The values \(\alpha\) and \(\beta\) are the complex-valued vector components of the state, also called **probability amplitudes**.

In OCaml:

```ocaml
type qubit = {
  alpha : Complex.t;
  beta : Complex.t;
}
```

---

## 2. Basis States

The two standard basis states are

$$
|0\rangle=
\begin{pmatrix}
1\\
0
\end{pmatrix}
$$

and

$$
|1\rangle=
\begin{pmatrix}
0\\
1
\end{pmatrix}.
$$

They are represented as:

```ocaml
let zero_state : qubit = {
  alpha = { Complex.re = 1.0; im = 0.0 };
  beta  = { Complex.re = 0.0; im = 0.0 };
}

let one_state : qubit = {
  alpha = { Complex.re = 0.0; im = 0.0 };
  beta  = { Complex.re = 1.0; im = 0.0 };
}
```

---

## 3. The Plus State

A qubit may also exist in a superposition.

One important example is

$$
|+\rangle
=
\frac{1}{\sqrt2}|0\rangle
+
\frac{1}{\sqrt2}|1\rangle.
$$

As a vector,

$$
|+\rangle
=
\begin{pmatrix}
1/\sqrt2\\
1/\sqrt2
\end{pmatrix}.
$$

In OCaml:

```ocaml
let s = 1.0 /. sqrt 2.0

let plus_state : qubit = {
  alpha = { Complex.re = s; im = 0.0 };
  beta  = { Complex.re = s; im = 0.0 };
}
```

---

## 4. Normalization

A physical quantum state must be normalized.

For

$$
|\psi\rangle=
\begin{pmatrix}
\alpha\\
\beta
\end{pmatrix},
$$

the normalization requirement is

$$
|\alpha|^2+|\beta|^2=1.
$$

Equivalently,

$$
\|\psi\|=1.
$$

For a complex number

$$
z=a+bi,
$$

its squared magnitude is

$$
|z|^2=a^2+b^2.
$$

OCaml's

```ocaml
Complex.norm2
```

computes this value.

The total squared magnitude of a qubit is therefore:

```ocaml
let magnitude_squared qbit =
  Complex.norm2 qbit.alpha
  +. Complex.norm2 qbit.beta
```

Because floating-point arithmetic is not exact, normalization is checked using a small tolerance:

```ocaml
let epsilon = 1e-10

let is_normalized qbit =
  abs_float (magnitude_squared qbit -. 1.0) < epsilon
```

---

## 5. From Amplitudes to Probabilities

Suppose

$$
|\psi\rangle
=
\alpha|0\rangle+\beta|1\rangle.
$$

The components \(\alpha\) and \(\beta\) are not themselves probabilities.

A probability must be real and satisfy

$$
0\le P\le1.
$$

Quantum mechanics relates amplitudes to measurement probabilities using the **Born rule**.

For measurement in the standard basis,

$$
P(0)=|\alpha|^2
$$

and

$$
P(1)=|\beta|^2.
$$

The Born rule can therefore be thought of as applying

$$
f(x)=x^2
$$

to the magnitude of an amplitude:

$$
P(\alpha)=f(|\alpha|)=|\alpha|^2.
$$

In OCaml:

```ocaml
let born_rule qbit num =
  assert (is_normalized qbit);

  match num with
  | 0 -> Complex.norm2 qbit.alpha
  | 1 -> Complex.norm2 qbit.beta
  | _ -> assert false
```

---

## 6. Why Complex Phase Does Not Directly Change Probability

A complex amplitude can be written using polar form:

$$
z=re^{i\phi}.
$$

Euler's formula gives

$$
e^{i\phi}
=
\cos\phi+i\sin\phi.
$$

Its magnitude is

$$
|e^{i\phi}|=1.
$$

Therefore multiplying an amplitude by

$$
e^{i\phi}
$$

changes its phase but not its magnitude.

This motivates the requirement

$$
P(\alpha)
=
P(e^{i\phi}\alpha).
$$

OCaml can construct this complex phase using:

```ocaml
let e_i_phi phi =
  Complex.polar 1.0 phi
```

Phase will become important later when interference and quantum gates are introduced.

---

## 7. Simulating Measurement

Once the Born rule gives

$$
P(0)
$$

and

$$
P(1),
$$

measurement can be simulated using a random number

$$
r\in[0,1).
$$

If

$$
r<P(0),
$$

the measurement returns `0`.

Otherwise it returns `1`.

```ocaml
let outcome qbit =
  let num = Random.float 1.0 in

  if num < Complex.norm2 qbit.alpha
  then 0
  else 1
```

For the plus state,

$$
P(0)=0.5
$$

and

$$
P(1)=0.5.
$$

Therefore repeated measurements should statistically approach a 50/50 distribution.

---

## 8. Monte Carlo Measurement

Repeated measurements can be simulated using a tail-recursive loop.

```ocaml
let rec loop_check num num_one_state qbit =
  if num = 0 then
    num_one_state
  else
    loop_check
      (num - 1)
      (num_one_state + outcome qbit)
      qbit
```

The accumulator counts how many measurements produced `1`.

For example, one million measurements of the plus state should produce approximately

```text
P(0) ≈ 0.5
P(1) ≈ 0.5
```

although individual runs will fluctuate because the measurement process is probabilistic.

---

## 9. Random Quantum States

A general pure single-qubit state can be written as

$$
|\psi\rangle
=
\cos\left(\frac{\theta}{2}\right)|0\rangle
+
e^{i\phi}
\sin\left(\frac{\theta}{2}\right)|1\rangle.
$$

Therefore,

$$
\alpha=
\cos\left(\frac{\theta}{2}\right)
$$

and

$$
\beta=
e^{i\phi}
\sin\left(\frac{\theta}{2}\right).
$$

Using Euler's formula,

$$
\beta=
\sin\left(\frac{\theta}{2}\right)\cos\phi
+
i
\sin\left(\frac{\theta}{2}\right)\sin\phi.
$$

This representation is automatically normalized because

$$
\cos^2\left(\frac{\theta}{2}\right)
+
\sin^2\left(\frac{\theta}{2}\right)
=
1.
$$

The current generator is:

```ocaml
let generate_random_state () =
  let theta = Random.float Float.pi in
  let phi = Random.float (2.0 *. Float.pi) in

  {
    alpha = {
      Complex.re = cos (theta /. 2.0);
      im = 0.0
    };

    beta = {
      Complex.re =
        sin (theta /. 2.0) *. cos phi;

      im =
        sin (theta /. 2.0) *. sin phi
    };
  }
```

These states are valid normalized qubits.

Note that choosing \(\theta\) uniformly does **not** produce a uniform distribution over the Bloch sphere. Uniform Bloch-sphere sampling will be implemented later.

---

## 10. Testing

The project uses assertions to verify mathematical properties.

Examples include:

```ocaml
assert (is_normalized zero_state);
assert (is_normalized one_state);
assert (is_normalized plus_state);
```

Born-rule behavior can also be checked:

```ocaml
assert (
  abs_float (born_rule zero_state 0 -. 1.0)
  < epsilon
);

assert (
  abs_float (born_rule plus_state 0 -. 0.5)
  < epsilon
);
```

Randomly generated states can be tested with:

```ocaml
for _ = 1 to 1000 do
  assert (is_normalized (generate_random_state ()))
done
```

Statistical measurement tests use a larger tolerance because random experiments will not exactly equal their theoretical probabilities.

---

## Current Progress

Implemented:

* [x] Complex amplitudes
* [x] Single-qubit state representation
* [x] \(|0\rangle\)
* [x] \(|1\rangle\)
* [x] \(|+\rangle\)
* [x] Normalization
* [x] Approximate floating-point equality
* [x] Born-rule probabilities
* [x] Random measurement outcomes
* [x] Repeated Monte Carlo measurements
* [x] Random normalized pure states
* [x] Mathematical assertions and tests

---

## Next Steps

The next major feature is **post-measurement state change**.

Currently,

```text
qubit -> measurement outcome
```

is simulated.

The next version will implement

```text
qubit -> (measurement outcome, resulting state)
```

so that

$$
\alpha|0\rangle+\beta|1\rangle
$$

becomes

$$
|0\rangle
$$

after measuring `0`, or

$$
|1\rangle
$$

after measuring `1`.

After measurement, the project can move on to:

* quantum state collapse
* repeated measurements
* matrix representation of operators
* Pauli-X gate
* Hadamard gate
* interference
* Bloch sphere representation
* multi-qubit states
* tensor products
* CNOT
* Bell states
* entanglement
* time evolution
* Schrödinger equation simulations

---

## Running

The current program can be run directly with:

```bash
ocaml main.ml
```

or, when using Dune:

```bash
dune exec quantum
```

---

## Goal

The long-term goal is to build quantum-mechanics simulations from first principles rather than hiding the mathematics behind a quantum-computing framework.

Each new feature should correspond directly to a mathematical concept:

$$
\boxed{
\text{learn the mathematics}
\rightarrow
\text{derive the algorithm}
\rightarrow
\text{implement it in OCaml}
\rightarrow
\text{test the physics}
}
$$

