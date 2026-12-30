# Matrices, functions and curves

This is the second half of the [README](../README.md), which has the table of all modules.

`Numbers.Matrix` has matrices of any size as plain values. `Numbers.Linear` solves with them. `Numbers.Spectrum` has eigenvalues, singular values and the matrix exponential. `Numbers.FFT` has Fourier transforms and convolution. `Numbers.Polynomial` has polynomials and their roots. `Numbers.Zeros` finds zeros of functions, `Numbers.Quadrature` integrates them. `Numbers.Interpolation` puts curves through points. `Numbers.Differential` follows differential equations. `Numbers.Minimum` finds minima, and `Numbers.Fitting` fits models to data. `Numbers.Sparse` has large matrices with few elements that are not 0. `Numbers.Complex` has complex numbers.

```oberon
MODULE Main;
(* Matrices as plain values: read, change, multiply, solve, fit,
   find eigenvalues, transform. *)
IMPORT Words := Numbers.Text, M := Numbers.Matrix, L := Numbers.Linear, S := Numbers.Spectrum, FFT := Numbers.FFT, Text, IO, C := IO.Console;

PROCEDURE Show(label, text: STRING);
BEGIN ASSERT(C.PrintLine(label + text) = IO.Ok) END Show;

PROCEDURE main(): INTEGER;
VAR a, b, x, hours, heat: M.Matrix; i, status, errorAt: INTEGER;
BEGIN
  (* Three equations. A semicolon ends a row. *)
  ASSERT(M.Parse("4 -2 1; -2 4 -2; 1 -2 4", a, errorAt) = M.Ok);
  ASSERT(M.Parse("11; -16; 17", b, errorAt) = M.Ok);
  status := L.Solve(a, b, x);
  Show("Solve: ", Words.Describe(status));
  Show("x = ", M.Format(x));
  Show("determinant = ", Text.FromReal(L.Determinant(a)));

  (* A matrix is a value: b becomes a copy, and nothing is closed. *)
  b := a; M.Set(b, 0, 0, 5.0);
  M.Multiply(a, b, b);
  Show("a * b =\n", M.Layout(b, 1));

  (* Fit a line to five readings. *)
  M.Zero(5, 2, hours);
  FOR i := 0 TO 4 DO M.Set(hours, i, 0, 1.0); M.Set(hours, i, 1, FLT(i)) END;
  ASSERT(M.Parse("20.1; 21.9; 24.2; 25.8; 28.0", heat, errorAt) = M.Ok);
  ASSERT(L.LeastSquares(hours, heat, x) = M.Ok);
  Show("heat = ", Text.FromReal(M.Item(x, 0)) + " + " + Text.FromReal(M.Item(x, 1)) + " * hours");

  (* a * vectors = vectors * the diagonal matrix of values *)
  ASSERT(M.Parse("2 1; 1 2", a, errorAt) = M.Ok); ASSERT(S.Symmetric(a, x, b) = M.Ok);
  Show("eigenvalues = ", M.Format(x));

  (* (1 + 2 t + 3 t^2) (4 + 5 t), and a spectrum: a row for each frequency *)
  ASSERT(M.Parse("1; 2; 3", a, errorAt) = M.Ok); ASSERT(M.Parse("4; 5", b, errorAt) = M.Ok);
  ASSERT(FFT.Convolve(a, b, x) = M.Ok); Show("product = ", M.Format(x));
  ASSERT(M.Parse("0; 1; 0; -1", a, errorAt) = M.Ok); ASSERT(FFT.Forward(a, x) = M.Ok);
  Show("spectrum = ", M.Format(x));

  (* No answer is a status, and x stays as it was. *)
  ASSERT(M.Parse("1 2 3; 4 5 6; 7 8 9", a, errorAt) = M.Ok); ASSERT(M.Parse("1; 2; 4", b, errorAt) = M.Ok);
  status := L.Solve(a, b, x);
  Show("Solve: ", Words.Describe(status));
  Show("condition about ", Text.FromReal(L.Condition(a)))
RETURN 0
END main;
END Main.
```

It prints:

```text
Solve: The operation succeeded.
x = 1.0; -2.0; 3.0
determinant = 36.0
a * b =
 25.0  -18.0   12.0
-20.0   24.0  -18.0
 13.0  -18.0   21.0
heat = 20.06 + 1.97 * hours
eigenvalues = 1.0; 3.0
product = 4.0; 13.0; 22.0; 15.0
spectrum = 0.0 0.0; 0.0 -2.0; 0.0 0.0; 0.0 2.0
Solve: The matrix is singular or too close to it. Condition tells how close. For least squares with dependent columns take Spectrum.MinimumNorm.
condition about 1.1289255357536787e17
```

## Matrices

A matrix is a value. Assign it, pass it, keep it in a record or an array, and forget it. Nothing is closed. A new variable is the 0 by 0 matrix. A vector is a matrix with one column. Rows and columns count from 0. Results come last, and a result may be the same variable as an operand.

| Task | Calls |
|---|---|
| Make | `Parse`, `Zero`, `Identity`, `FromRows`, `FromArray`, `FromDiagonal` |
| Make a large one | `Fill` from its place, or the module `Numbers.Draft`, in any order |
| Elements | `Get`, `Set`, and for vectors `Item`, `SetItem` |
| Size | `Rows`, `Columns` |
| Arithmetic | `Add`, `Subtract`, `AddScaled`, `Scale`, `Multiply`, `Transpose`, `Dot`, `Map` |
| Parts | `Row`, `Column`, `SetRow`, `SetColumn`, `TakeRows`, `TakeColumns`, `Stack`, `Beside`, `Diagonal`, `GetRows` into an array |
| Questions | `Equal`, `IsSymmetric`, `IsFinite`, `Largest`, `Norm`, `ColumnNorm`, `RowNorm` |
| Text | `Format` (one line, read back exactly by `Parse` if all elements are finite), `Layout` (aligned) |

**Mistakes stop the program.** An index outside the matrix, sizes that do not fit, or a size beyond the limit is a mistake in the program. It prints a line such as `Numbers.Matrix.Multiply: the sizes 2 by 3 and 2 by 2 do not fit` on stderr and stops as a false `ASSERT` does.

**Limit.** The memory of the computer: an element takes 8 bytes, and an operation needs room for its operands a second time, and a solver for some 8 times as much. The calls with a status ask the system first and answer `NoMemory` if it refuses. If it does not refuse, that is no promise: another program can take the memory before the work begins, and then the call traps or the system ends the program. Linux refuses what is larger than all its memory, and everything beyond a limit that was set for the program. macOS gives no reliable answer: it promises more than there is, and then the program slows down or is ended. The calls without a status, such as `Multiply`, trap. `Zero` takes no memory for the elements that are 0. Only a size beyond `MaxElements`, 34359738368 or 256 GB, is refused at once, as a mistake. `Parse` answers `TooLarge` there.

**Large matrices.** A matrix is a value, and another variable may share its pieces, so `Set` and `SetItem` copy one stored piece for each call. That takes longer the larger the matrix is. To fill or change many elements, in any order, use a draft, the module `Numbers.Draft`:

```oberon
IMPORT Draft := Numbers.Draft, Matrix := Numbers.Matrix;
VAR d: Draft.Draft; a: Matrix.Matrix;

ASSERT(Draft.Start(1000, 1000, d) = Draft.Ok);  (* all elements 0 *)
FOR i := 0 TO 999 DO
  FOR j := 0 TO 999 DO Draft.Put(d, i, j, 1.0 / FLT(i + j + 1)) END
END;
ASSERT(Draft.Finish(d, a) = Draft.Ok)           (* a is the matrix, d is closed *)
```

| Call of `Draft` | What it does |
|---|---|
| `Start(rows, columns, d)`, `Edit(a, d)` | open a draft of zeros, or one that holds `a`, which stays as it is |
| `Put(d, row, column, value)`, `Get(d, row, column)` | write and read, in any order |
| `Append(d, value)` | the next element behind the last row, for numbers from a file whose count is not known: `Start(0, columns, d)` |
| `PutRows(d, start, count, values)` | whole rows out of an `ARRAY OF REAL`, row by row. `Matrix.GetRows(a, start, count, values)` is the way back |
| `Finish(d, a)` | the matrix. `TooFew` if the last row is not full. Then the draft stays open |
| `Drop(d)` | give the draft up. Without `Finish` or `Drop` it keeps its memory |

A draft is one thing, not a value. After `b := a` the first of the two that is used goes on: written to, finished, dropped, or opened anew with `Start` or `Edit`, which gives up what both held. Any call on the other but `Drop`, `Start` and `Edit` then stops the program and says so. `Get` only looks and decides nothing. So a record that holds a draft can be moved. Before you assign another draft to a variable whose own is still open, call `Drop`, or the memory of the old one is not given back. NaN and infinity go into the matrix as they are.

`Matrix.Fill(1000, 1000, Hilbert, a)` makes a matrix from a function of the place, and `FillWith` from one that needs numbers of your own.

## Linear equations

| Call | Result |
|---|---|
| `Solve(a, b, x)` | `a * x = b`, a square matrix and any number of right-hand sides |
| `LeastSquares(a, b, x)` | the x with the least sum of squares of `a * x - b` |
| `Prepare(a, s)`, `SolveWith(s, b, x)` | the same, with the work on `a` done once. A `Solver` is a plain value |
| `Inverse(a, x)` | the inverse |
| `Determinant(a)`, `DeterminantParts(a, exponent)` | a REAL, or a fraction and a power of two when that would overflow |
| `Condition(a)` | how much an error in `a` can grow in the answer, in the column sum norm |
| `LU(a, l, u, p)`, `QR(a, q, r)`, `Cholesky(a, l)` | the factors, as matrices |

| Status | Meaning |
|---|---|
| `Ok` = 0 | |
| `InvalidRange` = 1, `TooFew` = 4 | points out of order, too few points, or a tolerance that is not positive |
| `TooLarge` = 3 | the answer passes the largest REAL, or there would be more elements than there is room for |
| `NotFinite` = 5 | an operand holds a NaN or an infinity |
| `Undefined` = 6 | there is no answer, as for a division by the polynomial 0 |
| `NoMemory` = 8 | the system refuses the memory that the work would take |
| `Syntax` = 10 | the text is not a matrix |
| `Singular` = 21 | singular, or too close to it for a reliable answer |
| `NotSymmetric` = 22, `NotPositive` = 23 | `Cholesky` needs both properties |
| `Unfinished` = 7 | a limit was reached first, one of yours or of `Defaults` |
| `NotSettled` = 24 | an iteration does not lead to a result |
| `SameSign` = 25 | the function has the same sign at both ends |
| `Contradiction` = 26 | the slopes given do not fit the values of the function |
| `Undetermined` = 27 | the data do not tell all the parameters of a fit apart |
| `NotCounted` = 28 | eigenvalues were found, but one of those asked for may be missing |

On failure every result keeps its old value. After `NotSettled` and `Unfinished`, `Integrate`, `Iterate`, `Near`, `Lowest` and the fits store the best they reached, with an error or an uncertainty that says how little is known.

**Reasons.** Some records also have a `reason`: why the work ended there. `Why(reason)` puts it into words. A reason has the same number in every module, and 0 stands for a record that no call has filled yet.

| Reason | Meaning | Where |
|---|---|---|
| `Limited` = 80 | a limit was reached first | `Minimum`, `Fitting`, `Sparse` |
| `Stuck` = 81 | more steps do not help | `Minimum`, `Fitting`, `Sparse` |
| `Level` = 82 | the slope is about 0 | `Minimum`, `Fitting` |
| `Bracketed` = 83, `AtEnd` = 84 | a minimum of one variable, inside or at an end | `Minimum` |
| `Curved` = 85 | the slope is 0 and the function curves up on all sides | `Minimum` |
| `Endless` = 86 | the function goes down without end | `Minimum` |
| `Away` = 87 | a parameter still moves and may belong at infinity | `Fitting` |
| `Settled` = 88 | more steps would not change the last digits | `Sparse` |
| `Reached` = 89, `Vague` = 90 | the tolerance was reached; with `Vague`, x may still be far from the answer | `Sparse` |
| `Counted` = 91, `Missing` = 92, `Unclear` = 93 | eigenvalues: none is missing, some are, or that could not be told | `Sparse` |

**Limits.** A limit of 0 or less allows nothing: the status is `Unfinished`. `Lowest`, `Highest` and `Near` of `Sparse` are the exception for a small matrix, up to 2 k + 23 rows for k eigenvalues: they solve it directly, with no steps to count, and answer `Ok`.

## Large sparse systems

`Numbers.Sparse` has matrices in which most elements are 0. Only the others are stored, so 10000 equations with 5 elements each take the room of 50000 elements and not of 100 million. A sparse matrix is a plain value and does not change once it is built.

```oberon
Sparse.Start(n, n, list);                       (* an empty list for an n by n matrix *)
Sparse.Add(list, row, column, value);           (* in any order; the same place twice adds up *)
status := Sparse.Finish(list, a);
status := Sparse.Solve(a, b, answer);           (* a * answer.x = b *)
status := Sparse.Lowest(a, 4, modes);           (* the 4 smallest eigenvalues *)
```

The heated plate in `examples/linear` is a complete program.

| Call | Result |
|---|---|
| `Start`, `Add`, `Finish` | a matrix from a list of elements |
| `FromDense(a, b)`, `ToDense(a, b)` | from and to `Matrix.Matrix` |
| `Rows`, `Columns`, `Count`, `Get`, `Entry` | read it. `Count` counts the elements that are not 0, and `Entry` lists them |
| `IsSymmetric`, `Transpose`, `Combine`, `Product`, `Multiply` | calculate. `Combine(s, a, t, b, c)` is s a + t b, and `Multiply(a, x, y)` takes a full x |
| `Solve(a, b, answer)` | solve by factors: the usual way |
| `Prepare(a, solver)`, `SolveWith(solver, b, answer)` | the same, with the factors made once |
| `Iterate(a, b, answer)` | solve by steps, for systems whose factors do not fit |
| `Lowest`, `Highest`, `Near` | some eigenvalues of a symmetric matrix, with their vectors |
| `Report(answer)`, `ReportPairs(pairs)`, `Why(reason)` | in words |

**Building.** Values at the same place are added with about 32 digits. A place where they add up to 0 is not stored, and `Count` does not count it. A NaN or an infinity in the list makes `Finish` answer `NotFinite`, a sum beyond the largest REAL `TooLarge`. A place outside the matrix is a mistake in the program and stops it. Rows and columns may stay empty, and a matrix may have 0 rows.

**Solving.** `Solve` takes any square matrix. It need not be symmetric, and a symmetric one need not be positive: rows are exchanged where a pivot is too small, so `0 1; 1 0` and systems with conditions (0 in the lower right corner) are solved like others. The order of the unknowns is chosen to keep the factors sparse. The elements of the factors are counted before room is taken for them: all at once if the places of the elements are symmetric, else column by column. If they need more than 64 million elements, or 1 GB, the status is `Unfinished`. Raise `limits.fill` and call `SolveWithin` or `PrepareWithin`, or use `Iterate`. A matrix that is singular, or so close to it that the answer would mean little, gives `Singular`, even if this b has answers.

**What the numbers of an answer mean.** Each is the worst over the columns of x.

| Field | Meaning |
|---|---|
| `residual` | the largest element of \|b - a x\|, summed with about 32 digits |
| `backward` | x solves exactly a system in which no element of a and b differs from yours by more than this part of itself |
| `error` | the largest distance of an element of x from the exact answer, divided by the largest element of x |
| `condition` | if a and b change by a small part p of themselves, x changes by about `condition` p at most, measured like `error` |

After `Solve`, `error` and `condition` are estimates made with the factors (Hager, Higham). They are seldom too small, and are not proofs. `error` is about the numbers as they are stored. If they were rounded before, x is off by about `condition` * 1.1e-16 more.

**Solving by steps.** `Iterate` needs little more room than the matrix. `Ok` says that `backward` is at most the tolerance, 1e-12 unless you set `answer.tolerance` before. It does not say that x is close to the exact answer. `answer.error` is infinite where nothing is known about that, and `Report` then prints "unknown". A bound is proved, not estimated, for matrices like those of networks and of heat, where the diagonal is strong enough. Nothing is ever assumed about the eigenvalues. The status is `NotSettled` although the tolerance was reached if the bound is a tenth of x or more, or if there is no bound and b - a x stays above a millionth of b. So a system that has no answer is not taken for solved when x grows without end. A singular system that has answers, like a plate that nothing holds, gives one of them with an unknown error.

**Eigenvalues.** `Lowest` gives the smallest, going up; `Highest` the largest, going down; `Near` those closest to a number, the closest first. A double eigenvalue comes twice. The matrix must be symmetric to the last bit, else the status is `NotSymmetric`. For others take `Spectrum`, with full matrices.

- `errors[i]` bounds a distance: some eigenvalue lies within `errors[i]` of `values[i]`. For a vector v of length 1 there is one within the length (2-norm) of a v - value v. This holds with every status, and does not say which eigenvalue it is.
- What makes it the i-th is the count. With `Ok` the eigenvalues were counted by the signs in the factors of a - s (Sylvester), for numbers s that keep clear of the eigenvalues, with the rounding of these factors bounded. Then `errors[i]` bounds the distance to the i-th eigenvalue itself. For `Near` it means that no eigenvalue was left out that is closer than the last one by more than its error.
- If the count shows that there are others, or if no number s was clear enough to decide, the status is `NotCounted`. The values found are there with their errors, and `ReportPairs` says that one may have been missed.
- The last eigenvalue asked for may have equals that were not asked for. The search then finds up to 3 more, counts them all, and gives you as many as you asked for. If there are more equals than that, it counts what lies before the group, however many they are. That count works with about 32 digits and with twice the room of the usual factors. `limits.fill` needs no more for it than for the search. Which vectors you get of such a group is free. The errors of the group are then larger: about 1e-11 of the largest eigenvalue, and at most some 1e-9 of it.
- For a small matrix all eigenvalues are found at once with a full matrix, and there is nothing to count. This is so if the order is at most 2 * count + 23. The errors mean the same.

## Accuracy

**Solve, Inverse and LeastSquares** scale the matrix by powers of two, compute an approximate inverse and check that it inverts the matrix. They then correct the answer with residuals of about 32 digits until it settles. `Ok` therefore means more than that the elimination ran.

The promise has a relative and an absolute part. No fixed number of digits can reach an element that is exactly 0, or tiny because everything in it cancels. Such an element comes back tiny, not as 0.

> error of x[i] <= 2^-52 |x[i]| + m * 2^-100 * S * c[i]

- m is the number of rows, and c[i] is the power of two that column i of `a` was multiplied by.
- For `Solve` and `Inverse`, S is the largest element of |a^-1| |a| |x|, all in the scaled units. It is at most the condition of the scaled matrix times the largest element of the scaled answer. So with a condition of 1e10 an element 1e10 times smaller than the largest still has all its digits, and an exact 0 comes back as about 1e-18 times the largest or less. For `Inverse` this holds for each column by itself.
- For `LeastSquares`, S is the largest element of |a^+| (|a| |x| + |b| + |r|) + |(a'a)^-1| |a'| |r|, where a^+ is the pseudo-inverse, a' the transpose and r what `a * x` leaves of `b`. The last term grows with the square of the condition. `Singular` is answered where it could pass 2^-40 of the largest element of the answer and also 2^-73 of the largest of |a^+| |b|, or where the condition of the scaled matrix passes about 2^51. So a b at right angles to all columns has the answer 0, or something as tiny: an exact 0 can come back as 1e-60. The answer is improved at least twice. The last step is then either at most u times the largest element of the answer or at most m * 2^-102 of the largest of |a^+| |b|, or the status is `Singular`.

This was checked for every element, with S computed in exact fractions: 76 systems for each of four seeds, up to 40 rows, with exact zeros among the answers. They include Hilbert, Vandermonde, Kahan, graded, badly scaled, rank-deficient and nearly singular matrices, and inverses with zeros beside elements of 1e12. The largest relative error beyond the absolute part was 0.74 * 2^-52. Systems with whole answers were checked up to 200 rows, and least squares up to 200 by 80. The 2^-100 rests on these measurements and an estimate of the roundings, not on a formal proof.

**Scaling.** The powers of two for rows and columns are found first, and then each element is scaled once. Whatever powers of two you multiply rows and columns by, the answer has the same digits, and a singular system stays singular. This was tested with powers up to 2^900 and down to 2^-900. Digits are lost only in an element that is below 2^-1022 after it was scaled, beside others from 1 to 2. `Singular` is answered if the inverse is so large that they could count. `LU`, `Cholesky`, and the eigenvalues and singular values scale a matrix down only if it comes near the largest REAL. So a small number beside a large one keeps its digits there too.

**Determinant** is found with about 32 digits. For a matrix of whole numbers it is exact while the product of the row sums stays below about 2^80. For the well-conditioned matrices above it was the exact value, correctly rounded.

**Factors.** With u = 2^-53 and n the larger size, the largest residuals seen, measured with 32 digits, were: `QR` 1.2 n u of the column of `a`, columns of `q` orthonormal to 2.8 m u for m rows, `LU` 0.3 n u of the largest element of `u`, `Cholesky` 1.5 n u of the largest element of `a`. The tests allow 4, 4, 2 and 2.

**Products** are formed in the ordinary way. An element of `Multiply(a, b, c)` is off by at most about n u times the sum of |a| |b| that makes it. `Dot` and `Norm` add with about 32 digits.

## Eigenvalues and singular values

`Numbers.Spectrum`:

| Call | Result |
|---|---|
| `Symmetric(a, values, vectors)` | real eigenvalues, going up, and orthonormal vectors in the columns. `a` must be symmetric to the last bit |
| `Values(a, values)` | the eigenvalues of any square matrix. Each row of `values` has a real and an imaginary part |
| `General(a, values, re, im)` | the same with vectors: column k of `re` and `im` belongs to row k of `values` |
| `SVD(a, u, s, v)` | `a = u * diag(s) * v'` for any shape, singular values going down. With k the smaller of m and n, `u` is m by k and `v` n by k |
| `Rank(a, rank)` | how many singular values pass max(m, n) * 2^-52 times the largest |
| `SpectralNorm(a, norm)` | the largest singular value |
| `MinimumNorm(a, b, x)` | least squares of any rank and shape: of all best answers the shortest |
| `PseudoInverse(a, x)` | the matrix that does this for every `b` |
| `Exponential(a, x)` | the sum of a^k / k! |

`General` puts the values in order of the real part, then of the imaginary part. For a real matrix they come in exact conjugate pairs. A vector has length 1, and its largest element is real and positive.

**What is promised**, with u = 2^-53 and n the larger size. The residuals were formed with 32 digits, for matrices of 0 to 120 rows (general ones to 100), among them graded and badly scaled with elements from 2^-500 to 2^500, rank-deficient, defective, zero, Hilbert, and ones scaled by 1e290 and 1e-290.

| Result | Bound promised | Largest seen |
|---|---|---|
| `Symmetric`: each element of `a V - V W` | 8 n u times the largest element of `a` | 3.3 |
| `SVD`: each element of `a V - U S` and `a' U - V S` | the same | 4.2 |
| Orthonormal vectors, both calls | 8 n u | 3.0 |
| `General`: each element of `a V - V W` | the same as `Symmetric` | 7.9 |

`Symmetric`, `SVD` and `General` check these bounds for every vector before they answer `Ok`. So do the calls that rest on singular values. A result that misses them is not given out: the status is `NotSettled`.

For `Symmetric`, `SVD` and `General` there is one exception. If the largest element of `a` is below about 1e-308, the values may be so small that they are rounded once more to fit into a REAL, after the check. That moves each of them by up to 2.5e-324, which there can be far more than the bound. Nothing better can be stored.

`General` first tries more. For a vector that misses the bound, the singular vectors of `a` less the value give a better one. If no vector can do, the value moves by a few units first, so it can differ from that of `Values` in the last digits.

All matrices of 0 and 1 of order 1 to 4 are among the tests, 66066 in number, with their exact rank and determinant. So are thousands of small whole numbers with many zeros, equal rows and few independent rows, up to 6 by 6.

So the values are the exact ones of a matrix that differs from `a` in the last digits. What that means for the values themselves was compared with exact characteristic polynomials, for 108 matrices of up to 12 rows for each of four seeds:

- **Symmetric.** Up to 11 rows every value was within 1e-14 u of the largest, that is correct to all digits or nearly so, since the vectors sharpen the values. The promise for any size is n u times the largest. `Symmetric` turns pairs of rows (Jacobi). From 16 rows on, if the largest elements of all rows lie within a factor of a million, it goes by way of three diagonals, which takes fewer steps. With turns, a small eigenvalue of a positive matrix keeps nearly all its digits down to about 2^-50 of the largest, however different the rows are.
- **Singular values.** The largest error was 1 u times the largest singular value. A small singular value therefore has few correct digits, or none below that.
- **General.** A simple value is within 8 n u |a| K, where K is its own condition, the reciprocal of the cosine between its left and right vector. The largest seen was 3.7. A value that occurs k times in a defective matrix is only good to about the k-th root of u. That is a property of the matrix. The columns of vectors are then nearly equal.
- **Rank** is a judgement on rounded numbers. The limit is the usual one. For another, count the values of `SVD` yourself.
- **Exponential.** Each element is within 2^-52 relative plus n * 2^-100 * T. T is what relative errors of 1 in every squaring add up to. It starts as |R| |R| for R = exp(a / 2^s) and each of the s squarings makes it |R| T + T |R| + |R| |R|. All elements tested were within that. So `exp` of a matrix with large negative eigenvalues, where the plain series loses everything, keeps its digits.

**Every iteration ends.** Jacobi rotations stop after 60 sweeps and the QR iterations after 60 steps for one eigenvalue. The status is then `NotSettled` = 24, and results are unchanged. No matrix tested came near the limit. Cyclic matrices, on which the usual shifts stand still, are among the tests.

`TooLarge` is answered if a result passes the largest REAL. `Exponential` also answers it above a column sum norm of 2^45.

**Time.** The time grows with the third power of the rows. `SVD` takes longer than `Symmetric` because it turns pairs of columns until all are perpendicular (Jacobi), several rounds over all pairs, where `Symmetric` goes by way of three diagonals.

## Fourier transforms and convolution

`Numbers.FFT`. A signal is a matrix with a row for each element: one column if it is real, two (real and imaginary parts) if it is complex. A spectrum has two columns.

| Call | Result |
|---|---|
| `Forward(x, y)` | y[k] = the sum over j of x[j] exp(-2 pi i j k / n) |
| `Inverse(y, x)` | x[j] = 1/n times the sum over k of y[k] exp(+2 pi i j k / n), so it undoes `Forward` |
| `ForwardReal(x, half)` | y[0] to y[n DIV 2] of a real signal. The others are their conjugates |
| `InverseReal(half, n, x)` | the real signal of n elements |
| `Convolve(a, b, c)` | c[k] = the sum of a[i] b[k - i], with m + n - 1 elements. This multiplies polynomials |
| `Cyclic(a, b, c)` | the same for two signals of one length that repeat |

- **Any length** from 0 to `MaxLength`, 4294967296, if the memory holds it: 32 bytes for an element, and 160 where the length is not a power of two. A power of two takes the radix 2 method, any other length the method of Bluestein. Longer ones are `TooLarge`.
- **Accuracy.** The work is done with about 32 digits and rounded once. With n elements in the result, each part is within 2^-52 relative plus n * 2^-100 * the sum of all magnitudes, or for a convolution the product of the two sums. So an exact 0 may come back as something like 1e-32. Each of four seeds compared about 7000 parts with the defining sums, for lengths up to 134. In all, 98 percent were correctly rounded. The rest were within 1 unit of 2^-52 beyond the absolute part.
- **Exact cases.** The spectrum of a real signal is symmetric to the last bit. A convolution can be exact, zeros included. Let all elements of a be multiples of one power of two p, and those of b of another, q. For whole numbers both are 1 or more. Let N be the smallest power of two that is not below m + n - 1. The convolution is exact if N |a| |b| < 2^96 p q, where |a| is the root of the sum of squares. An element that has more than 53 bits is then rounded once. Two signals of 700 whole numbers up to 2^26 have N |a| |b| below 2^73, for example. This was compared with integer sums up to 700 elements. Beyond the condition the bound above holds.
- **Time.** Those digits have a price. A length that is not a power of two takes several times as long as one that is.

## Polynomials

`Numbers.Polynomial`. A polynomial is a vector. Element k belongs to x^k, so `6; -5; 1` is 6 - 5 x + x^2. Zeros at the end do not count.

| Call | Result |
|---|---|
| `Evaluate(p, x)`, `EvaluateAt(p, z, r)` | the value at a real or a complex number |
| `Add(p, q, r)`, `Multiply(p, q, r)`, `Derivative(p, r)`, `Integral(p, r)`, `Degree(p)` | |
| `Divide(p, q, quotient, remainder)` | p = quotient * q + remainder. `Undefined` = 6 if q is 0 |
| `Roots(p, roots, errors)` | all roots with their multiplicity, a row each for the real and the imaginary part, and a bound for the error of each |

- **Values** are within 2^-52 relative plus n * 2^-100 * the sum of |p[k] x^k|, for n coefficients. So (x - 1)^3 in powers of x has all its digits near 1.
- **Quotients and remainders** are within 2^-52 relative plus n * 2^-98 * what the same division gives if nothing cancels.
- **Roots** have an error bound that is more than an estimate. The discs with these radii round the roots hold all true roots. A disc that touches no other holds exactly one, and a group of m that touch holds m. This is a theorem of Smith. A margin covers the rounding in the radii. For the coefficients as given, not as they were before you rounded them. A simple root that is not badly conditioned has a radius of about 1 unit of 2^-53. A double root shows as two discs of about 1e-15 that touch, a fourfold one as four of about 1e-7.
- Complex roots come in exact conjugate pairs, and a root alone near the real axis is real.
- `TooLarge` is answered for roots beyond 2^1000 or below 2^-1000 other than 0 and `NotSettled` if the iteration reaches its limit of 500 rounds.

Values, quotients and remainders of over 100 cases for each of five seeds agreed with exact fractions to the last digit or within the bound. The discs were checked against roots with 150 digits, up to degree 25, among them Wilkinson's polynomial, multiple roots, pairs of roots 1e-10 apart and coefficients of 1e200.

## Functions as arguments

The modules below take a function. The plain way is a procedure `F(x: REAL): REAL`. A function with parameters of its own takes a context too. Extend `Functions.Context` with them, and use the call whose name ends in `With`:

```oberon
TYPE Wave = RECORD (Functions.Context) speed: REAL END;

PROCEDURE Height(x: REAL; VAR c: Functions.Context): REAL;
RETURN Math.Sin(c(Wave).speed * x) - 0.5
END Height;

VAR w: Wave; z: Zeros.Zero;
  w.speed := 3.0; status := Zeros.FindWith(Height, w, 0.0, 0.5, z);
```

The function may change its context, for example to count calls or to remember a failure. A function that returns a NaN gives the status `NotFinite`.

**An error estimate is not a proof.** A program sees a function only at the points where it asks. Whatever happens between them is unknown to it. The estimates below are made to be too large rather than too small, and the tests include functions made to mislead them. But a function can be made that misleads any of them.

## Zeros of functions

`Numbers.Zeros`. A `Zero` has `value`, `error`, `rest` (what the function returns at the value) and `calls`.

| Call | Result |
|---|---|
| `Find(f, a, b, zero)` | a zero between a and b, where f must have different signs |
| `Newton(f, a, b, zero)` | the same for a procedure that gives the function and its derivative. It never leaves the range |
| `Widen(a, b, f)` | make a range longer until f changes sign on it, or returns 0 at an end |

- There is no tolerance. The range is made smaller until its ends are neighbouring REALs with the change of sign between them. `error` is their distance. If f returns exactly 0 on a stretch, `error` reaches to its ends.
- What is certain is that the numbers f returned change sign there. It is a zero of the function you mean if that one is continuous, and as far as the rounding inside f allows.
- `NotSettled` means that the sign changes at a jump or a pole. That is judged by how f shrinks towards the place. A slope so steep that neighbouring REALs do not show it looks the same.
- `SameSign` means that there may be no zero, or an even number of them.
- `Widen` takes a 0 that comes from underflow for a zero: exp(-x) is never 0, but its REAL is from about 746 on. It moves in long strides, so it can pass over two zeros close together.
- It always ends. At most every fourth step halves the range, so about 500 calls are the limit. Ordinary zeros took 46 on average in the tests, among them ranges from -1e300 to 1e300 and zeros at 1e-200.

## Integrals

`Quadrature.Integrate(f, a, b, r)` integrates f from a to b. Either end may be infinite: `Numbers.Infinity` or its negative. The record `r` has:

- `tolerance`, which you may set before the call. The aim is `error <= tolerance * size`. 0 stands for 1e-10.
- `value`, and `error`, the estimate of how far off it may be.
- `size`, the integral of the magnitude of f. So an integral that is 0 because its halves cancel is no special case.
- `calls`, how often f was asked. After a million calls the status is `Unfinished`. sin(102400 x) from 0 to 1 needs 740779 calls, sin(409600 x) needs 3295135. To allow more, or less, call the full form:

```oberon
VAR limits: Quadrature.Limits;

Quadrature.Defaults(limits); limits.calls := 4000000;
status := Quadrature.IntegrateWithin(Wave, c, 0.0, 1.0, limits, result)
```

  The function is never called more often than that. The first look at f needs room for 638 calls, so with less there is no value, and `error` is infinite. A limit above 19 million has no more effect.

The rule of Kronrod with 21 points is compared with that of Gauss with 10 of them, and the worst panel is halved until the differences together are small enough. Ends where f is infinite are not asked for.

**How good is the estimate?** Tested with tolerances from 1e-2 to 1e-13 on 20 integrals with known values, among them 1/sqrt(x) and x^-0.9 from 0, peaks, oscillations and infinite ranges, and on 1600 functions with a kink, a jump or a root at a place anywhere in the range. The true error was never larger than the estimate. The closest was 0.25 of it. On smooth functions the estimate is mostly thousands of times too large.

**Places inside where f is infinite**, such as |x - q|^p with p between -1 and 0 or log |x - q|. The estimate adds up what all further halvings would change. With 3002 functions of this kind at three tolerances each, a quarter with the logarithm and a quarter with p above 0, it was never too low. But the REALs beside q are too far apart to get close to it. With p below about -0.3 the default tolerance is often out of reach, and the answer is `NotSettled`. Shift the variable so that q is 0 and cut the range there: then 1/sqrt(x) and x^-0.9 are found to 1e-13.

**What misleads it.** f is asked at 319 places first, and a peak between them is not seen. On an infinite range these places crowd about 0, or about the finite end, so a peak far out is easily missed: at 2000 they are hundreds apart. If f was 0 at all of them, it is asked at up to 1518 more, on an infinite range at distances up to 1e30 that grow by a fifth each time. Places that are the same REAL count once. This finds every bell curve whose deviation is at least 1/400 of its distance, such as the normal density with mean 1990 and deviation 15, and on a finite range one of 1/50000 of the range. A peak that is 0 outside of its width, such as a box, must be a fifth of its distance wide to be found for certain. What is narrower can still be missed, with the status `Ok` and an error of 0: exp(-1e14 (x - 0.4)^2) from 0 to 1 gives 0, and that case is in the tests. A second peak beside one that was seen is not looked for either.

`size` = 0 means that f was 0 wherever it was asked. If you know where a peak is, shift x so that it is at 0, give finite ends near it, or cut the range there and add the integrals. In the middle of the range f is always asked, so exp(-1e8 x^2) from -1 to 1 is found.

**A narrow peak far from 0** can put the tolerance out of reach, because the places x themselves are rounded. The estimate for exp(-(w (x - q))^2) stays near 6e-17 * |q| * w of the size, however often f is asked: 3e-12 for q = 0.5 and w = 100000. A tolerance below that ends as `Unfinished` after a million calls, and a higher limit does not help. Shift the variable so that the peak is at 0, or allow more: the same peak at 0 reaches 1e-12 with 3385 calls.

`NotSettled` means that the tolerance cannot be reached, or that the integral seems to be infinite: panels were halved 50 times and lost no weight. The record then holds the best value reached and its `error`, which is infinite in the second case. 1/x from 0 is refused for every tolerance tested, from 0.03 down. So are integrals like sin(x)/x to infinity, which exist only because the parts cancel. Tolerances below about 1e-14 cannot be reached.

## Curves through points

`Numbers.Interpolation` makes a `Curve` from two vectors of the same length. The first must increase.

| Call | Curve |
|---|---|
| `Linear(xs, ys, curve)` | straight from point to point |
| `Spline(xs, ys, curve)` | smooth, with two continuous derivatives. Gives a cubic back as it was. Near a step it swings past the points |
| `Monotone(xs, ys, curve)` | smooth, and between two points it stays between their values and does not turn |

`At(curve, x)`, `Slope(curve, x)` and `Integral(curve, a, b)` read it. At a point the curve is exactly the value given. Outside the range of the points the answer is a NaN, because the points say nothing there.

For many places, such as a drawing, take `AtAll(curve, xs, ys)`: it sets `ys` to the curve at every element of the vector `xs`, exactly as `At` gives it. The order of `xs` is free. `xs` and `ys` may be the same variable.

The curves were compared with exact fractions. The largest difference was 2.7 units of 2^-53 of the sum of the magnitudes of the terms, and the tests allow 4. A value below about 1e-30 of the largest one may come out in place of an exact 0.

**Between the points a curve is a guess.** `Doubt(curve, x)` estimates how far off it is, by a comparison with the curve through every other point. That is an estimate and not a proof. On 8 test functions with 21600 places, among them a kink, a step and a wave with few points, the error was larger than the doubt at 484 places. 335 of them belong to sin(20 x) with 6 to 46 points for 13 waves, where the error reached 33 times the doubt. For sin(pi x) at whole numbers the points are all 0, and so is the doubt.

## Minima

`Numbers.Minimum` looks for the place where a function is least.

| Call | Finds |
|---|---|
| `Between(f, a, b, low)` | a minimum of a function of one variable between two ends, without slopes |
| `Near(f, start, point)` | a minimum of several variables near a start, without slopes |
| `SlopedNear(f, start, point)` | the same for a function that sets its slopes too |

Each has a form with `With` for a function with a context. There may be up to 64 variables. Set `point.lower` and `point.upper` before the call for bounds, and the function is never asked outside them.

```oberon
PROCEDURE Valley(x: ARRAY OF REAL): REAL;
RETURN 100.0 * (x[1] - x[0] * x[0]) * (x[1] - x[0] * x[0]) + (1.0 - x[0]) * (1.0 - x[0])
END Valley;

VAR point: Minimum.Point; start: Matrix.Matrix;
  status := Matrix.Parse("-1.2; 1", start, errorAt);
  status := Minimum.Near(Valley, start, point);        (* point.at is 1; 1 *)
```

**Every answer is a local one.** The function may be lower elsewhere. Try several starts if that matters. `point.reason` says why the search ended, and `Why(reason)` says it in words:

| Reason | Status | Meaning |
|---|---|---|
| `Bracketed`, `AtEnd` | `Ok` | one variable: higher on both sides, or lowest at an end |
| `Curved` | `Ok` | the slope is 0 as far as the digits tell, and the function curves up all round. This speaks for a minimum |
| `Level` | `Ok` | the slope is about 0, and more is not known. It may be a flat minimum such as x^4, or none, such as exp(-x) far out. One variable: on one side at least f was no higher as far as the end |
| `Stuck` | `NotSettled` | nothing lower by more than rounding was found, but the slope is not 0. The function may have a kink or end there, and the point may be far from a minimum |
| `Endless` | `NotSettled` | the function goes down without end |
| `Limited` | `Unfinished` | the limit of calls was reached, a million unless you call `NearWithin` or `SlopedNearWithin` with another |

With `NotSettled` and `Unfinished` the record still holds the best point reached. `Report(point)` gives all of it as text. It also tells the `value`, the largest `slope`, and the number of `calls`. `errors` estimates how far each variable is from the minimum, and is infinite unless the reason is `Curved`.

The function should be smooth. Without slopes a search takes many calls: 3450 for the valley above, against 1005 with slopes. If the slopes do not fit the values at the start, the status is `Contradiction`.

**Tested** on 15 functions of the collection of Moré, Garbow and Hillstrom, with the values printed there. For 6400 functions made around a known minimum the true distance was within `errors`, and at most 0.78 of it. For 7000 minima in one variable it was within `error`.

## Fits

`Numbers.Fitting` finds the parameters that make a model fit data best, by least squares. The model need not be linear in them.

```oberon
PROCEDURE Rising(x: REAL; p: ARRAY OF REAL): REAL;
RETURN p[0] * (1.0 - Math.Exp(-p[1] * x)) END Rising;

VAR fit: Fitting.Fit;
  status := Fitting.Curve(Rising, xs, ys, start, fit);
```

`Residuals(f, c, points, start, fit)` is the general form. Use it for points that are known better or worse, and for data with more than one x.

- `parameters`, and `uncertainties`, the standard deviation of each that follows from the scatter of the points. `covariance` is the matrix behind them. They take the model as right and the errors of the points as independent.
- An uncertainty that is not known is infinite. That is so for a parameter that the data do not determine, with as many parameters as points, and after `NotSettled` and `Unfinished`. `Text.FromReal` stops the program on an infinity. `Report(fit)` prints the whole fit safely, and `Matrix.Number(x)` a single number.
- `errors` is another thing: how far a parameter may be from the exact least sum by rounding.
- `squares`, `deviation`, `slope`, `rank`, `calls` and `reason` tell what was reached and why the fit ended.

`Undetermined` means that the data do not tell all parameters apart, as for `a * b * x`, where only the product counts. The fit then holds one of many answers, and the uncertainties of the parameters concerned are infinite. A parameter that belongs at infinity mostly ends this way too. `NotSettled` means that no end was reached, and `Unfinished` that the points were asked for a million times, or as often as you allow with `ResidualsWithin`. In both cases the fit holds the best so far.

**The answer is a local one here too.** Start near the truth. For the reference problem MGH09 of NIST the first start printed there leads into a valley without an end, and the status is `NotSettled`.

**Tested** with six reference problems of NIST: Misra1a, DanWood, MGH09, MGH10, BoxBOD and Rat42. All agree with the certified parameters to 9 digits and with the certified deviations to 7, from both starts, but for MGH09 as said. 200 more fits were compared with a linear fit of the same data.

## Differential equations

`Numbers.Differential` follows a system y' = f(t, y) from a given start. The equations are a procedure that sets the slope of each element:

```oberon
PROCEDURE Fall(t: REAL; y: ARRAY OF REAL; VAR dy: ARRAY OF REAL);
BEGIN dy[0] := y[1]; dy[1] := -9.81 END Fall;

VAR path: Differential.Path; first: Matrix.Matrix;
  status := Matrix.Parse("100; 0", first, errorAt);
  status := Differential.Start(0.0, first, path);
  status := Differential.Solve(path, Fall, 2.0);
  height := Differential.At(path, 1.5, 0);
```

| Call | Result |
|---|---|
| `Start(t, first, path)` | a path that stands at the state `first`, with 1 to 256 elements |
| `Solve(path, f, end)` | the path from its start to the time `end`, forwards or backwards |
| `At(path, t, i)` | element i at any time on the path, a NaN outside it |
| `State(path, t, state)` | the whole state as a vector |
| `Error(path, i)` | the estimated error of element i, the largest on the path |
| `Time(path, k)` | the time after step k, for k from 0 to `path.steps` |

Set `path.tolerance` before `Solve`, or leave it at 0 for 1e-8. `Ok` means that the estimated error of each element is at most the tolerance times the largest magnitude it had, or at most 1e-13 of the largest element.

The method is that of Dormand and Prince, of order 5. The client `tests/linear-tables` checks its coefficients against the 17 equations that make a method one of order 5. The path is followed twice at once, the second time with half the steps, and the differences give the error. So the error covers what early steps do to later ones, not only the last step. If it is too large, all is done again with smaller steps.

**How good is the estimate?** The paths were compared with known solutions and with series of 60 digits for the equations of Lorenz, Kepler and van der Pol and for two kinds that feed on each other, with tolerances from 1e-2 to 1e-10. On all of these the true error was within the estimate, also between the steps, and at most 0.5 of it. In 1200 more tests with a kink or a jump at a place anywhere, the estimate was too low 3 times, up to 4.2 times. The error was then less than a hundredth of the tolerance.

**An estimate is not a proof.** A push that is over between two of the times f was asked for goes unnoticed. The tests have one with a width of 1e-7 that gives 0 with an error of 0. How short a push can be depends on the steps, and those on the slope beside it and on the tolerance. This was measured with bell-shaped pushes at 100 places each, beside the slopes 0, 1, t, cos t, cos 20t, e^t, 4t^3 - 3t^2 + 1, -y and y (2 - y), on ways of length 0.01 to 100. It is no promise for other equations:

| Deviation, as a part of the way | Missed with `Ok`, tolerance 1e-8 | tolerance 1e-3 |
|---|---|---|
| 1/500 | none | none |
| 1/1000 | none | up to 1 of 100 |
| 0.0007 | none in 14 of 15 cases, 8 of 100 beside t on a way of 100 | up to 18 |
| 1/2000 | up to 47 | up to 56 |
| 1/10000 | up to 100 | 61 to 100 |

If you know when something happens, solve to a time shortly before it, then in a second call to one shortly after it, and go on from there. Each call takes 20 steps or more on its own way, so over a short way the steps are short. There is no setting for a largest step.

`Unfinished` means that 50000 steps were not enough. `SolveWithin` takes another limit, `limits.steps`. `NotSettled` means that the tolerance cannot be reached. y'' = -y up to t = 6400 needs 399736 steps. The states of all steps are kept: 256 equations take 8 KB for a step. For some equations a higher limit does not help: that is so for paths that react too strongly to small changes, such as those of Lorenz up to the time 100, and for equations with parts that fade much faster than the rest, called stiff. This method is not for stiff equations. `NotFinite` means that f gave no finite number, that it did not set an element, or that the solution goes to infinity.

## Complex numbers

`Numbers.Complex` has `Complex`, a record with the fields `re` and `im`: `Set`, `FromPolar`, `Add`, `Subtract`, `Negate`, `Conjugate`, `Scale`, `Multiply`, `Divide`, `Abs`, `Argument`, `Sqrt`, `Exp`, `Log`, `Power`, `Equal`, `IsFinite`, `Format`. No call fails or traps. `FromRow` and `ToRow` move one between a record and a row of a list from `Spectrum` or `FFT`.

- **Accuracy.** Each part of a result is within 1 unit of 2^-52, relative, also where the ordinary formulas cancel, overflow or underflow. In 3214 comparisons for each of five seeds, numbers on both axes included, every part was correctly rounded. The oracle is exact fractions and decimals of 800 digits. `Power` keeps this while the imaginary part of `w * Log(z)` is below about 2^40.
- **Branch cuts.** `Argument`, `Log`, `Sqrt` and `Power` are cut along the negative real axis. The sign of a zero imaginary part chooses the side: `Sqrt(-1 + 0i)` is `i` and `Sqrt(-1 - 0i)` is `-i`.
- **Whole powers** up to 1024 are formed by multiplication, so `(1 + i)^2` is exactly `2i`.
- **Infinities and NaN** follow Annex G of the C standard. A number divided by zero is infinite, and `z^0` is 1.

## Why matrices are values

Three designs were compared for the same example.

1. **Open arrays.** `a: ARRAY 3, 3 OF REAL` with `Solve(a, b, x)`. Indexing is `a[i, j]`, but every size is fixed when the program is compiled, a result needs an array declared to fit, and a procedure cannot make a matrix whose size it reads from a file.
2. **A pointer or handle.** Any size, and changes in place. But `b := a` gives two names for one matrix, every matrix needs a `Close` on every path, and a forgotten one leaks.
3. **A record that holds BYTES**, as here. Any size, `b := a` copies, and the language reclaims the storage. The price is `Get` and `Set` in place of brackets, and a slower `Set`.

`FromRows` and `FromArray` take an ordinary array, so a program that has one can still use it.

All measurements here were made on macOS arm64.
