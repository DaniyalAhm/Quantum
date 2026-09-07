
(*This is because

A qubit is a normalized vector in C^2.

   {a+bi | a,b \in R}

such that the magnitude is always  1 
 *)
type qubit = {
    alpha : Complex.t;
    beta : Complex.t;
}



type matrix = {
  scaler:Complex.t;
    a : Complex.t;
    b : Complex.t;
    c : Complex.t;
    d : Complex.t;
}

let zero_state : qubit = {
  alpha = { Complex.re = 1.0; im = 0.0 };
  beta  = { Complex.re = 0.0; im = 0.0 };
}

let one_state : qubit = {
  alpha = { Complex.re = 0.0; im = 0.0 };
  beta  = { Complex.re = 1.0; im = 0.0 };
}

let s = 1.0 /. sqrt 2.0
let plus_state : qubit = {
  alpha = { Complex.re = s; im = 0.0 };
  beta  = { Complex.re = s; im = 0.0 };
}

(* Returns the complex number e^(i * phi) *)
let e_i_phi phi = 
  Complex.polar 1.0 phi

let pi = 4.0 *. atan 1.0
let magnitude_squared qbit =
  Complex.norm2 qbit.alpha +. Complex.norm2 qbit.beta


let epsilon : float = 1e-10


let is_normalized qbit =
  abs_float (magnitude_squared qbit -. 1.0) < epsilon
  


(*For any of this to be useful
we must convert the states into probablities
Thus we can doing stuffs with our one_state and our zero_state

Therefore |There exists| a state phi such that 
alpha in Complex
beta in Complex
phi = alpha(zero_state)+beta(one_state)

suppose there exists some function such that 

0<= P(alpha) <=1

thus P(alpha) =P(i*alpha)

Because in the complex plan they only differ by 90 degrees 
more over 
P(alpha)= P(e^(theta*i)* alpha)
since ( ∣eiθ∣=sqrt(cos2θ+sin2θ)=1 

thus there exists a function such that
P(alpha)=f(|alpha|)

For the plus state since the vector component are equal in magnitude 

P(plus_state.alpha)=P(plus_state.beta)
Thus
P(x \in plus_state)= 1/2 

Therefore 
f(x \in plus_state) = 1/2 
f(1/sqrt(2)) = 1/2


This is only true for vector components equal in magnitude, like the plus_state

f(x^2)




Therefore:

P(alpha) = |alpha|^2
P(beta)  = |beta|^2


 *)

let born_rule qbit num  = 
  assert (is_normalized qbit);
  match num with
  | 0 -> (Complex.norm2 qbit.alpha)
  | 1 -> (Complex.norm2 qbit.beta)
  | _ -> assert false (* Logically impossible branch *)

let unequal_state : qubit = {
  alpha = { Complex.re = sqrt 3.0 /. 2.0; im = 0.0 };
  beta  = { Complex.re = 0.5; im = 0.0 };
}

let () = Random.self_init ()
let outcome qbit =
  let num: float = Random.float 1.0 in 
  let check= if num > Complex.norm2 qbit.alpha then 1 else 0 in 
  check





let rec loop_check num num_one_state random_state =
  if num = 0 then
    num_one_state
  else
    loop_check (num - 1) (num_one_state + (outcome random_state) ) random_state


let generate_random_state() = 
  let theta= Random.float Float.pi  in 
  let phi = Random.float (2.0 *. Float.pi) in
  {alpha = { Complex.re = cos (theta /. 2.0); im = 0.0};
  beta = { Complex.re =  sin(theta /. 2.0) *. cos phi; im = sin(theta /. 2.0)*. sin phi };}

let approx_equal a b =
  abs_float (a -. b) < epsilon


let collapse() qbit = 
  let result = outcome qbit in 
  match result with
  | 1 -> (1, one_state)
  | 0 -> (0, zero_state)
  | _ -> assert false
  




let rec test_collapse current_state current_result loop  = 
  if loop = 0 then 
    true
  else if current_result = -1 then
    let result, new_state = measurement current_state in
    test_collapse new_state result (loop - 1)
  else 
    let result, new_state = measurement current_state in
    assert (result = current_result);
    assert (new_state = current_state);
    test_collapse new_state current_result (loop - 1)


let hadamard_gate = {
scaler ={ Complex.re = s; im = 0.0 };
a= { Complex.re = 1.0; im = 0.0 };

b={ Complex.re = 1.0 ; im = 0.0 };
c={ Complex.re = 1.0 ; im = 0.0 };
d={ Complex.re = -1.0; im = 0.0 }; }






let () =
  (* ========================================== *)
  (* QUBIT STATE TESTS                          *)
  (* ========================================== *)

  assert (is_normalized zero_state);
  assert (is_normalized one_state);
  assert (is_normalized plus_state);
  assert (is_normalized unequal_state);


  (* ========================================== *)
  (* MAGNITUDE / NORMALIZATION TESTS             *)
  (* ========================================== *)

  assert (approx_equal (magnitude_squared zero_state) 1.0);
  assert (approx_equal (magnitude_squared one_state) 1.0);
  assert (approx_equal (magnitude_squared plus_state) 1.0);
  assert (approx_equal (magnitude_squared unequal_state) 1.0);


  (* ========================================== *)
  (* BASIS STATE COMPONENT TESTS                 *)
  (* ========================================== *)

  assert (approx_equal (Complex.norm2 zero_state.alpha) 1.0);
  assert (approx_equal (Complex.norm2 zero_state.beta) 0.0);

  assert (approx_equal (Complex.norm2 one_state.alpha) 0.0);
  assert (approx_equal (Complex.norm2 one_state.beta) 1.0);


  (* ========================================== *)
  (* PLUS STATE TESTS                            *)
  (* ========================================== *)

  assert (approx_equal (Complex.norm2 plus_state.alpha) 0.5);
  assert (approx_equal (Complex.norm2 plus_state.beta) 0.5);


  (* ========================================== *)
  (* BORN RULE TESTS                             *)
  (* ========================================== *)

  assert (approx_equal (born_rule zero_state 0) 1.0);
  assert (approx_equal (born_rule zero_state 1) 0.0);

  assert (approx_equal (born_rule one_state 0) 0.0);
  assert (approx_equal (born_rule one_state 1) 1.0);

  assert (approx_equal (born_rule plus_state 0) 0.5);
  assert (approx_equal (born_rule plus_state 1) 0.5);

  assert (approx_equal (born_rule unequal_state 0) 0.75);
  assert (approx_equal (born_rule unequal_state 1) 0.25);


  (* All Born probabilities should add to 1 *)

  assert (
    approx_equal
      (born_rule zero_state 0 +. born_rule zero_state 1)
      1.0
  );

  assert (
    approx_equal
      (born_rule plus_state 0 +. born_rule plus_state 1)
      1.0
  );

  assert (
    approx_equal
      (born_rule unequal_state 0 +. born_rule unequal_state 1)
      1.0
  );


  (* ========================================== *)
  (* COMPLEX PHASE TEST                          *)
  (* ========================================== *)

  let z = e_i_phi (Float.pi /. 3.0) in

  (* |e^(i phi)|^2 = 1 *)
  assert (approx_equal (Complex.norm2 z) 1.0);


  (* ========================================== *)
  (* RANDOM STATE TESTS                          *)
  (* ========================================== *)

  let random_state = generate_random_state () in

  
  assert (is_normalized random_state);

  assert (
    approx_equal
      (born_rule random_state 0 +. born_rule random_state 1)
      1.0
  );


  (* Generate many random states and make sure
     every one is normalized *)

  for _ = 1 to 1000 do
    assert (is_normalized (generate_random_state ()))
  done;


  (* ========================================== *)
  (* MEASUREMENT OUTPUT TEST                     *)
  (* ========================================== *)

  for _ = 1 to 1000 do
    let result = outcome plus_state in
    assert (result = 0 || result = 1)
  done;


  Printf.printf "All deterministic tests passed.\n"
