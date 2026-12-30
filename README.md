# @oberon/math

Mathematics for Oberon-07z whose accuracy is stated and measured: elementary and special
functions, exact sums, statistics, probability distributions, hypothesis tests, number
theory, matrices, linear equations and eigenvalues, large sparse systems, transforms,
integrals, zeros, minima, fits and differential equations. And exact mathematics with answers you
can check: graphs, a SAT solver that proves what it says, linear and integer programs, polynomials,
formulas and Groebner bases, with whole numbers and fractions of any size. It adds to `Math` of the
standard library, which has the square root, exponential, logarithm and the basic
trigonometric functions, and repeats none of it. No module here is called `Math`, so a
program can import both.

- **A function of one number** is almost always the REAL nearest to the exact value, and
  whole numbers are exact. See [Accuracy](#accuracy).
- **A result found by steps or by equations** comes with an error or a condition that says
  how far to trust it. See [docs/LINEAR.md](docs/LINEAR.md).
- **An exact answer** is not rounded, and often comes with a proof that other code can check. See
  [Exact and discrete mathematics](#exact-and-discrete-mathematics).

```oberon
MODULE Main;
IMPORT N := Numbers, S := Numbers.Statistics, P := Numbers.Pairs, T := Numbers.Text,
  Text, IO, C := IO.Console;

PROCEDURE main(): INTEGER;
VAR hours, degrees: ARRAY 24 OF REAL; status: INTEGER; mean: REAL; line: P.Line;
BEGIN
  hours[0] := 0.0; degrees[0] := 20.1;
  hours[1] := 3.0; degrees[1] := 20.4;
  hours[2] := 6.0; degrees[2] := 20.9;
  status := S.Mean(degrees, 3, mean);
  IF status = N.Ok THEN status := S.FitLine(hours, degrees, 3, line) END;
  IF status = N.Ok THEN
    ASSERT(C.PrintLine("drift per hour " + Text.FromReal(line.slope)) = IO.Ok)
  ELSE ASSERT(C.PrintLine(T.Describe(status)) = IO.Ok)
  END
RETURN 0
END main;
END Main.
```

[examples/Main.ob](examples/Main.ob) is a longer one, and [examples/linear/Main.ob](examples/linear/Main.ob)
solves equations, fits a line and finds eigenvalues. [examples/ramsey](examples/ramsey/Main.ob) proves
that six people always include three who all know each other or three who are all strangers.

## Getting started

The commands use a Unix shell. Gritpack shows you the [Oberon](https://oberonlang.org) compiler licence and asks you to accept it.

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new friends
cd friends
gritpack add @oberon/math 1.0.0
gritpack add @oberon/stdlib 1.0.0
```

Put the first program above in `src/main.ob` and start it with `oberon run`. You need Oberon 1.2.0 or later.

## Find the module

| You have, or want | Module | Described in |
| --- | --- | --- |
| **Numbers and functions** | | |
| Elementary functions that `Math` lacks, constants, neighbours, tolerances, statuses | `Numbers` | [below](#numbers) |
| Gamma, error, incomplete gamma and beta functions and inverses, exponential and Fresnel integrals, Lambert W, zeta | `Numbers.Special` | [below](#special-functions) |
| Bessel functions J, Y, I and K of whole order | `Numbers.Bessel` | [below](#special-functions) |
| Elliptic integrals of Legendre and Carlson, and sn, cn, dn | `Numbers.Elliptic` | [below](#elliptic-integrals) |
| Complex numbers and their functions | `Numbers.Complex` | [linear](docs/LINEAR.md#complex-numbers) |
| Sums and sums of products without rounding | `Numbers.Sums` | [below](#statistics) |
| **Whole numbers** | | |
| Primes, factors, remainders, roots and counts over all of INTEGER | `Numbers.Integers` | [below](#whole-numbers) |
| Orders, primitive roots, square roots and logarithms of remainders | `Numbers.Residues` | [below](#whole-numbers) |
| The best fraction with a small denominator, 22/7 for pi | `Numbers.NearestFraction` | [below](#whole-numbers) |
| **Data and chance** | | |
| Mean, deviation, quantiles, sorting, lines, histograms of an array | `Numbers.Statistics` | [below](#statistics) |
| The same for a vector or a column of a matrix | `Numbers.Samples` | [below](#statistics-of-vectors-and-columns) |
| The same for values or pairs that arrive one by one | `Numbers.Running`, `Numbers.Pairs` | [below](#statistics) |
| Fifteen distributions: density, tails, inverses, samples | `Numbers.Distributions` | [below](#distributions) |
| Is a difference real? Tests with p values and confidence intervals | `Numbers.Tests` | [below](#hypothesis-tests) |
| The same for a vector or a column of a matrix | `Numbers.SampleTests` | [below](#tests-of-vectors-and-columns) |
| Recordings: filters, another rate, the delay between two, the spectrum | `Numbers.Signal` | [below](#recordings-and-filters) |
| The parameters of any formula that fit data best | `Numbers.Fitting` | [linear](docs/LINEAR.md#fits) |
| **Vectors and matrices** | | |
| Matrices of any size as plain values | `Numbers.Matrix` | [linear](docs/LINEAR.md#matrices) |
| The same while you fill or change it, in any order | `Numbers.Draft` | [below](#filling-a-matrix) |
| Linear equations, least squares, inverse, determinant | `Numbers.Linear` | [linear](docs/LINEAR.md#linear-equations) |
| Eigenvalues, singular values, the matrix exponential | `Numbers.Spectrum` | [linear](docs/LINEAR.md#eigenvalues-and-singular-values) |
| Large matrices in which most elements are 0 | `Numbers.Sparse` | [linear](docs/LINEAR.md#large-sparse-systems) |
| Fourier transforms and convolution | `Numbers.FFT` | [linear](docs/LINEAR.md#fourier-transforms-and-convolution) |
| **Functions and curves** | | |
| Polynomials and all their roots | `Numbers.Polynomial` | [linear](docs/LINEAR.md#polynomials) |
| Where a function is 0 | `Numbers.Zeros` | [linear](docs/LINEAR.md#zeros-of-functions) |
| Where a function is least | `Numbers.Minimum` | [linear](docs/LINEAR.md#minima) |
| Integrals | `Numbers.Quadrature` | [linear](docs/LINEAR.md#integrals) |
| A curve through given points | `Numbers.Interpolation` | [linear](docs/LINEAR.md#curves-through-points) |
| Differential equations from a given start | `Numbers.Differential` | [linear](docs/LINEAR.md#differential-equations) |
| Passing a function with parameters of its own | `Numbers.Functions` | [linear](docs/LINEAR.md#functions-as-arguments) |
| **Graphs and logic** | | |
| Sets of numbers without the limit of 63, and lists that grow | `Numbers.BitSet`, `Numbers.List` | [discrete](docs/DISCRETE.md) |
| Graphs, also with millions of vertices, and their text format | `Numbers.Graph`, `Numbers.Graph6` | [discrete](docs/DISCRETE.md) |
| Largest cliques and independent sets, counting and listing cliques | `Numbers.Clique` | [discrete](docs/DISCRETE.md) |
| Are two graphs the same? Canonical forms and automorphisms | `Numbers.Symmetry` | [discrete](docs/DISCRETE.md) |
| All graphs without a clique and an independent set of given sizes | `Numbers.Catalogue` | [discrete](docs/DISCRETE.md) |
| Statements that are true or false, and their text format | `Numbers.Formula`, `Numbers.DIMACS` | [discrete](docs/DISCRETE.md) |
| Can they all hold? The solver, and the checker of its proofs | `Numbers.SAT`, `Numbers.Proof` | [discrete](docs/DISCRETE.md) |
| Hard formulas in cases that can be stopped and resumed ([program](examples/cases/src/Main.ob)), and without like cases | `Numbers.Cases`, `Numbers.Breaking` | [discrete](docs/DISCRETE.md) |
| Linear and integer programs: writing, solving, checking | `Numbers.Program`, `Numbers.Optimum`, `Numbers.Certificate` | [discrete](docs/DISCRETE.md) |
| **Exact algebra** | | |
| Fractions of any size, and lists of them | `Numbers.Rational`, `Numbers.Rationals` | [algebra](docs/ALGEBRA.md) |
| Polynomials in any variables: arithmetic, common divisors, resultants | `Numbers.Algebra` | [algebra](docs/ALGEBRA.md) |
| Their factors, and all their real roots | `Numbers.Factors`, `Numbers.Roots` | [algebra](docs/ALGEBRA.md) |
| Formulas with functions: simplify, expand, differentiate, evaluate | `Numbers.Expression` | [algebra](docs/ALGEBRA.md) |
| Systems of polynomial equations | `Numbers.Groebner` | [algebra](docs/ALGEBRA.md) |
| **A status in words** | `Numbers.Text` | [below](#two-rules-for-failure) |

This page and those it links to show the way in. The comment above each call says exactly what it does, with its limits: `oberon doc` prints
them all for your project and what it uses.

A straight line through data is `Statistics.FitLine`, which also tells the errors of slope and
intercept. For any other formula take `Fitting`, and `Linear.LeastSquares` if the parameters
enter linearly. Samples are arrays in `Statistics` and vectors in `Samples` and the other modules on matrices:
`Matrix.FromArray` makes a vector of a whole array, whatever part of it you have filled.

Polynomials come in two kinds. `Polynomial` has REAL coefficients in a vector and finds complex roots
with a bound for the error. `Algebra` has exact fractions as coefficients and any variables, and
`Factors` and `Roots` belong to it.

Modules below `Numbers.Internal` are private and may change in any version. All others are for you.

## Filling a matrix

A `Numbers.Draft` is a matrix while you write it, in any order. `Finish` makes it a `Numbers.Matrix`.

```oberon
ASSERT(Draft.Start(1000, 1000, d) = Draft.Ok);
FOR i := 0 TO 999 DO
  FOR j := 0 TO 999 DO Draft.Put(d, i, j, 1.0 / FLT(i + j + 1)) END
END;
ASSERT(Draft.Finish(d, a) = Draft.Ok)
```

`Draft.Edit(a, d)` opens a matrix for changes, `Draft.Append` adds elements whose number is not known, and
`Draft.PutRows` takes whole rows from an array. [More](docs/LINEAR.md#matrices)

## Two rules for failure

- **A function of numbers** returns a REAL and never fails. Outside its domain it gives
  a NaN, at a pole a signed infinity. The comment above each function says which.
- **Anything that reads an array or a summary, or gives a whole number that may not
  exist or fit,** returns a status, `Numbers.Ok` or one of those below.
  On failure the result keeps its old value. An empty sample is a status.
- **No memory left.** Calls without a status, as in `Matrix`, stop the program when memory runs out, and so do `Samples` and
  `Signal`. `Tests`, `SampleTests` and most other calls that take much memory and have a status answer `NoMemory`. But the proofs of
  `SAT`, `Breaking` and `Cases` and the certificates of `Optimum` grow as texts and lists, and stop the program when they cannot.
  macOS promises more memory than it has, so there the program can end instead.

| Status | Meaning |
| --- | --- |
| `InvalidRange` | The count is outside the array, or an argument is out of range |
| `TooFew` | The sample is empty or too small for this statistic |
| `NotFinite` | The data hold a NaN or an infinity |
| `Undefined` | The value does not exist, as the correlation of a constant |
| `TooLarge` | The result exceeds the REALs, or a sample exceeds a limit |
| `NoSpace` | An array of yours is too short |
| `NoMemory` | Memory ran out |
| `Unfinished` | A limit was reached before the result was found. A higher one may help |
| `Syntax`, `Truncated`, `Corrupt` | The text is wrong, ends too early, or contradicts itself |
| `DivideByZero` | Division by zero, of exact numbers |
| `RatesDiffer`, `Unsound` | Of `Signal`: two rates differ, or a filter would not do what was asked for |
| `Internal` | A result did not pass its own check and is withheld. Please report it |

All statuses are declared in `Numbers`, each with one number in the whole package, and `Text.Describe`
has a sentence for each. Those of matrices, functions and curves, such as `Singular`, are in the
[table of docs/LINEAR.md](docs/LINEAR.md#linear-equations). `NotSettled` and `Unfinished` differ: the
first says that the steps of a method do not lead to a result, the second that a limit came first.
Some statuses belong to one module, such as `Different` of `Symmetry` and `NotImplied` of `Proof`. They
stand beside its constants, and its `Describe` knows them.
`SAT` and `Optimum` return an answer, such as `Unsatisfiable` or `Optimal`. If it is `Undecided`, `reason`
tells why, such as `ConflictLimit`, `TooLarge` or `NoMemory`, and `Why(reason)` says it in a sentence. A verdict
is never 0, so a comparison with 0 or `Ok` cannot pass by mistake.

## With and Within

Some calls come in more than one form, and the ending of the name says which:

- **`...With`** takes something prepared as well. `Integrate(f, ...)` takes a plain function, and
  `IntegrateWith(f, c, ...)` a function with a context, a record of yours that holds its
  parameters. `Linear.SolveWith(s, ...)` takes a solver from `Prepare`, so that the work on the
  matrix is done once.
- **`...Within`** takes limits, for work that can last very long. `Defaults(limits)` fills a
  record `Limits` with what the other forms use; then change what you like. 0 allows nothing, and neither
  does a number below 0, so what is left of a budget can be passed on as it is.
  If a limit is reached, the status is `Unfinished`, and `Describe` of that module names the
  field to raise. Where functions are taken, this form takes the context too.

```oberon
Quadrature.Defaults(limits); limits.calls := 4000000;
status := Quadrature.IntegrateWithin(Wave, c, 0.0, 1.0, limits, result)
```

## Numbers

```oberon
IsNaN, IsInfinite, IsNegative(x): BOOLEAN        IsNegative sees the sign of -0.0
NextUp, NextDown(x): REAL                        the neighbouring REALs
Between(a, b): REAL                              halfway in the order of the REALs
Ulp(x): REAL     UlpsApart(a, b): INTEGER        the spacing, and the distance in steps
IsNear(a, b, relative, absolute): BOOLEAN        equal within either tolerance
Expm1, Log1p, Log2, Log10, Cbrt, Hypot(x, y)
Sinh, Cosh, Tanh, Asinh, Acosh, Atanh, Asin, Acos, Atan
```

## Special functions

```oberon
Gamma, LogGamma, Digamma, Trigamma(x)            Beta, LogBeta(a, b)
Erf, Erfc(x)                                     InverseErf, InverseErfc(y)
GammaP, GammaQ(a, x)                             InverseGammaP, InverseGammaQ(a, p)
BetaP, BetaQ(a, b, x)                            InverseBetaP, InverseBetaQ(a, b, p)
ExpIntegral(x)     ExpIntegralE(n, x)           SinIntegral, CosIntegral(x)
ErfcScaled, Dawson(x)                            FresnelS, FresnelC(x)
LambertW, LambertWLower(x)                       Zeta, ZetaMinusOne(s)
Bessel.J, Y, I, K(order, x)
```

`P` is the lower part and `Q` the upper part, scaled to add up to 1. Take the one you
need. `1.0 - P` has lost its digits when P is near 1. The parameters `a` and `b` are any
REALs above 0, others give a NaN. The order of a Bessel function runs from
-1000000 to 1000000.

Some of these have more than one definition elsewhere. Here:

- `ExpIntegral` is Ei, a principal value for x above 0. E1 is `ExpIntegralE(1, x)`.
- `ErfcScaled(x)` is e^(x^2) `Erfc(x)`. Use it where `Erfc` has run to 0.
- The Fresnel integrals hold pi t^2 / 2, not t^2.
- `LambertW` solves w e^w = x from -1 up, `LambertWLower` from -1 down.
- `ZetaMinusOne` keeps its digits where `Zeta` is 1.

## Elliptic integrals

```oberon
y := E.K(0.25);                      (* 1.6857..., the parameter m = 0.25, the modulus k = 0.5 *)
y := E.F(phi, m);                    (* from 0 to the angle phi, any angle *)
E.Jacobi(u, m, sn, cn, dn)           (* all three from one call *)
```

**The argument is the parameter m = k^2, not the modulus k.** MATLAB, Mathematica and SciPy do
the same. Boost and the functions of C++17 take k: there `K(k)` is `E.K(k * k)` here. m is any
REAL up to 1, also below 0.

`K`, `E` and `CompletePi(n, m)` are complete. `F(phi, m)`, `IncompleteE(phi, m)` and
`IncompletePi(n, phi, m)` end at phi. `CarlsonF`, `CarlsonC`, `CarlsonD` and `CarlsonJ` are the
symmetric forms.

## Distributions

```oberon
status := D.Normal(100.0, 15.0, d);      (* InvalidRange if a parameter is out of range *)
D.Lower(d, 130.0)                        (* the chance of at most 130 *)
D.Upper(d, 130.0)                        (* the chance of more than 130 *)
D.InverseUpper(d, 0.01)                  (* what only 1 in 100 exceeds *)
D.Density(d, x)     D.Mean(d)     D.Variance(d)
```

After setting up nothing fails. The set-up calls are:

```oberon
Normal(mean, deviation)      LogNormal(logMean, logDeviation)    Uniform(low, high)
Exponential(mean)            Weibull(shape, scale)               Gamma(shape, scale)
ChiSquared(degrees)          Beta(a, b)                          Student(degrees)
F(above, below)              Binomial(trials, chance)            Poisson(mean)
NegativeBinomial(successes, chance)                              Geometric(chance)
Hypergeometric(population, marked, draws)
```

- **`Upper` is computed directly.** `1.0 - Lower` is 0 far out, `Upper` is not. In the
  same way use `InverseUpper` for a small chance of exceeding.
- **Whole values.** From `Binomial` on, `Upper(d, x)` leaves x itself out. The chance of
  at least x is `Upper(d, x - 1.0)`. `InverseLower(d, p)` is the least x whose `Lower`
  reaches p. `Density` is the chance of exactly x.
- **Failures are counted** by `NegativeBinomial` and `Geometric`, not trials: a success at
  once is 0.
- **Limits.** Shapes, scales, successes and the mean of `Poisson` are any REALs above 0. The
  chance of `Binomial` is from 0 to 1, the other two need one above 0. Three are narrower:
  - Degrees of freedom are at least 2^-1021, about 4.5e-308, since half of a smaller REAL is not
    always a REAL.
  - Trials go to `MaxCount`, 2^53. Beyond it a REAL does not tell every count from the next.
  - A population goes to `MaxPopulation`, 1e9. The tails of `Hypergeometric` are sums, which
    would take too long. It is a stopgap, see [TODO.md](TODO.md).
- **No value, no number.** The mean of Student with one degree of freedom is a NaN, and
  its variance with two is infinite.

### Samples

```oberon
Random.Seed(s, 42);
x := D.Sample(s, d);
status := D.Fill(s, d, count, values)
```

`Random` is the generator of the standard library. The same seed gives the same values:
only IEEE additions, multiplications, divisions and square roots go into them, so this
holds on every machine that computes these as the standard says.

**Never use samples for secrets.** Anyone who knows the seed or a few values can compute
the rest. Take keys, tokens and passwords from `Crypto.Random` of `@oberon/crypto`.

## Statistics

```oberon
status := S.Mean(values, count, mean);           (* the first count values *)
status := S.SampleVariance(values, count, v);    (* over count - 1 *)
status := S.PopulationVariance(values, count, v) (* over count *)
```

For a part from the middle, copy it first. This is the mean of `values[3]` to `values[7]`:

```oberon
status := S.Take(values, 3, 5, part);            (* from 3, five values *)
IF status = N.Ok THEN status := S.Mean(part, 5, mean) END
```

There is no plain `Variance`: `Sample...` and `Population...` say which divisor is meant.
The same holds for `Deviation`, `Covariance`, `Skewness` and `Kurtosis`. Kurtosis is the
excess over the normal distribution. The last two are in `Numbers.Running`:

```oberon
R.Add(s, x)                          (* no value is kept *)
R.Merge(s, t)                        (* as if s had seen the values of t too *)
status := R.SampleSkewness(s, g)     (* any statistic, at any time *)
```

A `Summary` is a plain value. A new one is empty, and it may be assigned. For an array
`S.Summarize` fills one in a single pass, and `S.SummarizePairs` does so for pairs.

`S.Quantile(values, count, p, q)` interpolates between neighbours at place
`(count - 1) * p`, counted from 0. This is type 7 of Hyndman and Fan, the default of R
and NumPy. `S.Median` is the quantile for 0.5. Neither needs a sorted array nor changes
the array. `S.Sort` sorts one, and `S.SortedQuantile` reads it.

`S.FitLine(x, y, count, line)` gives slope, intercept, both standard errors, the residual
deviation and r squared. With only two pairs the errors are NaN, as there is nothing to
estimate them from. `P.At(line, x)` reads off a value.

`S.Histogram(values, count, low, high, bins)` counts into `LEN(bins)` equal intervals. An
interval holds its lower edge, the last one also `high`. Values outside are left out.
A value beside an edge is placed by exact arithmetic.

`Sums.Sum` adds REALs and products without any rounding until it is read.
`Sums.Total`, `Sums.Dot`, `Sums.Norm` and `Sums.MulAdd` do so in one call. The first three
answer `TooLarge` if no REAL holds the result.

### Statistics of vectors and columns

`Numbers.Samples` has the same calls for a vector of `Numbers.Matrix`, without a count. Here a table
holds the hour in column 0 and the temperature in column 1 (`V` is `Numbers.Samples`, `M` is `Numbers.Matrix`):

```oberon
M.Column(table, 0, hours); M.Column(table, 1, degrees);
status := V.Mean(degrees, mean);
IF status = N.Ok THEN status := V.FitLine(hours, degrees, line) END   (* degrees for each hour *)
```

**The order of x and y counts.** `FitLine(hours, degrees, line)` gives the degrees for each hour.
`FitLine(degrees, hours, line)` gives the hours for each degree, which is another line. No status can warn
of that. What was set or is known comes first, what was measured second.

**Why there are two modules.** `Statistics` works on arrays and needs no heap, so it runs in a program built
with `--heap none`. Matrices live on the heap, and so does `Samples`. Both use the same code for each
calculation, and the tests compare them bit for bit.

A table is not taken for a vector: the program stops and says `take a column first: Matrix.Column`. It
also stops when x and y have different lengths. An empty vector gives `TooFew`. `Samples.Sort(values,
sorted)` leaves `values` alone unless you give the same variable twice.

## Recordings and filters

`Numbers.Signal`. A `Recording` holds its rate and its samples together: a row for each moment,
a column for each channel. The samples are an ordinary matrix.

```oberon
x.rate := 1000.0; x.samples := vector;                       (* 1000 samples a second; G := Numbers.Signal *)
status := G.LowPass(4, 40.0, 1000.0, f);                     (* order 4, edge at 40 Hz *)
IF status = G.Ok THEN status := G.ApplyBothWays(f, x, y) END; (* y keeps what is below 40 Hz *)
IF status = G.Ok THEN status := G.Resample(y, 250.0, z) END
```

| Call | What it does |
| --- | --- |
| `LowPass`, `HighPass(order, edge, rate, f)` | Butterworth filters |
| `BandPass`, `BandStop(order, low, high, rate, f)` | the same for what lies between two edges |
| `ChebyshevLow(design, f)` | falls faster, with waves in what passes |
| `FirLow(design, f)` | no feedback: delays all frequencies alike and keeps the shape of pulses |
| `FromSections`, `FromTaps` | a filter that was made elsewhere |
| `Response(f, frequency, z)` | the gain and the shift of the phase at one frequency |
| `Apply(f, x, y)` | filters forwards. The result is delayed |
| `ApplyBothWays(f, x, y)` | filters forwards and backwards. No delay, and the gain counts twice |
| `Start(f, s)`, `Feed(s, piece, y)` | filters while the recording arrives |
| `Resample(x, rate, y)` | another rate, up or down |
| `Correlate(x, y, r)`, `Delay(x, y, d)` | how alike two recordings are at each shift, and how much later y is |
| `Power(x, p)`, `PowerInParts(x, window, length, p)` | which frequencies it holds |

- **Rates are compared.** A filter keeps the rate that it was designed for and answers `RatesDiffer` for
  another recording. `Resample` first.
- **A design that cannot be kept is refused.** The gain of each finished Butterworth or Chebyshev filter is
  compared with its formula at 131 points for each edge. If one is off by more than 1e-15 of the full gain, the status is
  `Unsound`. Between the points nothing was found for edges from 2e-5 of the rate on. At the narrowest edges it was up to 2.6e-15 for Butterworth and
  for ripple up to 3 dB, and 2.8e-12 for 60 dB. Order 40 with an edge at a millionth of the rate is fine; of order 4, an edge at 1e-9 is too, and
  one at 1e-10 is not. `FirLow` measures its attenuation, at both edges and at eight frequencies or more for each tap, and takes
  more taps until it holds.
- **Very narrow edges.** The taps of `FirLow` grow with rate / width, and the time and the memory to design them with them.
  Using such a filter takes as many products for each sample. A design that would need more than 1048576 taps gets `TooLarge` at once,
  and the filter stays as it was. Allow a wider edge or less attenuation, or `Resample` to a lower rate first.
- **Pieces.** `Feed` gives exactly the values of `Apply`, bit for bit, for pieces of any length.
- **Ends.** `Apply` counts all before the first sample as 0. `ApplyBothWays` and `Resample` continue the recording,
  turned about its end points. Near the ends the result leans on that.
- **Aliasing.** `Resample` takes out what lies above half the lower rate, to a millionth (120 dB). Up to 0.9 of that
  half all passes, to a millionth as well. A wave sent from 1000 to 900 samples a second and back came out within 4e-6 of its size.
- **NaN.** A sample that is not finite gives `NotFinite`. Fill gaps before.
- **Accuracy.** Filters work with 32 digits and round once. `Apply`, `ApplyBothWays`, `Response` and `Correlate` were within 0.51 ulp of
  exact arithmetic at all points tested, for 22 designs and a list of taps (`ApplyBothWays` for 11 of these 23), and `Delay` within 4. Where parts of a response cancel, the error is about 1e-21 of
  the full gain at an edge of a millionth. `Resample` is good to 3e-15 of the samples, and the densities to 1e-14 of the largest.
- **Lengths.** For `PowerInParts` choose a length that is a power of two, since that makes the least work.
- **No detour for many taps.** `Apply` adds up the products for each sample, however many taps there are. A Fourier transform of blocks
  would be faster for thousands of taps, but its rounding depends on where the blocks begin. Then `Feed` would no longer give the
  bits of `Apply`. For a whole recording of one channel `FFT.Convolve(taps, x.samples, y)` is the quick way: the first values of `y`,
  as many as there are samples, are those of `Apply` but for the last digits. The taps of a `FirLow` filter are what `Apply` gives for
  a 1 with zeros behind it.

## Hypothesis tests

```oberon
status := H.Welch(before, 12, after, 15, r);        (* H := Numbers.Tests *)
IF status = N.Ok THEN
  (* r.p both ways, r.less if before is lower, r.greater if it is higher *)
  status := H.Interval(r, 0.95, low, high)          (* for the difference of the means *)
END
```

Every test fills a `Result`: `statistic`, `p`, `less`, `greater`, `degrees`, `estimate`
and `exact`. `p` is twice the smaller of `less` and `greater`, at most 1. Fisher's test adds up all
tables that are not likelier instead. The tests of Pearson and of Kolmogorov and Smirnov have no direction: there `p`
is the chance of a statistic at least as large, and `less` and `greater` are NaN. `exact` is
`FALSE` for an approximation. A p below 2.2e-308 is never called exact either: no REAL holds its digits, and it
may come out as 0. Only `KolmogorovSmirnov` gives 0 as exact, if up to 2000 values all lie at one end of the range
of the distribution or beyond it.

The spread of a sample keeps its digits beside values of any size. `Undefined`
says that there is no statistic, as for values that are all the same. `TooLarge` says that no
REAL holds it, and p is next to 0 then, below 1e-153. In `GoodnessOfFit` this means that
something was counted where next to nothing was expected, often a mistake in the expected values.
In a t test the difference itself can be too large for a REAL too, and says nothing about p.

| Call | Question | p |
| --- | --- | --- |
| `OneSample(x, count, mean, r)` | Is the mean this one? | exact for normal data, from 2 values |
| `Paired(x, y, count, r)` | Is the mean difference 0? | exact for normal differences, from 2 pairs |
| `TwoSample(x, countX, y, countY, r)` | Same mean, given one variance? | exact for normal data, from 2 values each |
| `Welch(x, countX, y, countY, r)` | Same mean? | approximate, for normal data, from 2 values each |
| `Variance(x, count, variance, r)` | Is the variance this one? | exact for normal data, from 2 values |
| `VarianceRatio(x, countX, y, countY, r)` | Same variance? | exact for normal data, from 2 values each |
| `GoodnessOfFit(observed, expected, count, fitted, r)` | Do counts follow these proportions? | approximate, see below |
| `Independence(table, rows, columns, r)` | Do rows and columns depend? | approximate, see below |
| `Fisher(a, b, c, d, r)` | The same for 2 by 2 | exact, for a total up to 1e9 |
| `MannWhitney(x, countX, y, countY, r)` | Does x tend to be larger? | exact up to 100 values together, or up to 1000 with at most 8 in one sample |
| `Wilcoxon(x, y, count, r)` | Do differences spread evenly around 0? | exact up to 200 pairs that differ |
| `KolmogorovSmirnov(x, count, d, r)` | Does x follow `d`? | exact up to 2000 values |
| `KolmogorovSmirnovTwo(x, countX, y, countY, r)` | Same distribution? | exact while `countX * countY` is at most 1000000 |

The exact tests by ranks and by paths take ties into account. How far the approximations
are off, as an absolute error of p in data without ties:

- **Chi squared of counts** needs an expected count of 5 or so in every cell. `r.smallest`
  is the least one. With 2 to 5 equal cells of 5 expected, a p below 0.1 was off by up to
  0.02, larger ones by up to 0.23.
- **Mann-Whitney** beyond the limits: one side is off by up to 0.0008 for 50 and 51 values,
  0.0032 for 9 and 92. Do not use it with fewer than 9 in one sample and more than 1000
  together: with a single value in one the error is 0.06. Many ties make it larger: for 9 and 92
  values with only four different ones it was 0.018.
- **Wilcoxon** beyond 200 pairs: up to 0.0005 for one side.
- **Kolmogorov-Smirnov** beyond the limits: about 0.00001 for one sample, up to 0.004 for
  two with 100 values or more in each, 0.013 with 10 in one.
- **Welch** depends on the ratio of the true variances. Over ratios from 0.0001 to 10000 and
  19 pairs of sizes up to 1000, the chance of a p at or below a stated level was off that
  level by up to 0.08 with 2 values in the smaller sample, 0.03 with 3, 0.009 with 5, 0.002
  with 10 and 0.0005 with 20. The worst is at 0.05: with 2 values against 1000, a p of 0.05
  can mean 0.13. This is an integral over the two variances, compared with drawn samples.

`tests/tools/measure` holds the program that found these errors, from exact chances.

`Interval` serves the means, the variances and the odds ratio of Fisher's test. For the
other tests it gives `Undefined`. The tests by ranks have intervals of their own, after
Hodges and Lehmann, which need the data:

```oberon
status := H.ShiftInterval(before, 12, after, 15, 0.95, estimate, low, high);
status := H.PairedShiftInterval(x, y, 20, 0.95, estimate, low, high)
```

- **`ShiftInterval`** belongs to `MannWhitney`: how far x lies above y. `estimate` is the
  median of all differences between a value of x and one of y.
- **`PairedShiftInterval`** belongs to `Wilcoxon`: the middle of the differences
  `x[i] - y[i]`. `estimate` is the median of the means of two of them. Differences of 0
  count here, though `Wilcoxon` leaves them out.
- The ends are exact where the test is, and approximate beyond. With ties the interval is
  as wide as without, so it holds the true shift at least as often as stated.
- Few values cannot support a high confidence. 3 against 3 values give `TooFew` for 0.95.

The interval of the odds ratio is the exact conditional one. `Wilcoxon` compares the differences `x[i] - y[i]` as rounded to REALs.
Rounding can part a tie: 0.3 - 0.2 and 0.5 - 0.4 are different REALs. Give whole numbers where ties matter, such as tenths or cents.

The tests that sort leave your arrays alone and work on copies. They take up to 3037000499 values in all samples together,
and say `TooLarge` for more.

### Pairs or two samples?

`Paired` and `TwoSample` look alike and answer different questions. Take `Paired` if `x[i]` and `y[i]` belong together,
as the same patient before and after. Take `TwoSample` or `Welch` if they are different patients. Here are the same twelve
numbers with both (`V` is `Numbers.SampleTests`, `M` is `Numbers.Matrix`):

```oberon
status := M.Parse("142; 128; 155; 137; 149; 133", before, errorAt);
status := M.Parse("138; 125; 149; 135; 144; 131", after, errorAt);
status := V.Paired(before, after, r);       (* r.p = 0.0027: each patient has less *)
status := V.TwoSample(before, after, r)     (* r.p = 0.5155: two groups that hardly differ *)
```

The patients differ far more from each other than before from after. Only `Paired` takes that out. No status can warn of the
wrong choice. The same holds for `Wilcoxon`, which is for pairs, and `MannWhitney`, which is not.

### Tests of vectors and columns

`Numbers.SampleTests` has the tests that read samples for a vector of `Numbers.Matrix`, without a count. The samples of
`Paired`, `Wilcoxon` and `PairedShiftInterval` must have the same length, and the program stops if they have not. The others take
any two lengths. Both modules fill the same `Result`, and `Numbers.Tests.Interval` reads it. `SampleTests` copies the samples
into arrays and lets `Numbers.Tests` do the work, so both give the same bits.

## Whole numbers

```oberon
IF I.IsPrime(n) THEN ... END;                    (* I := Numbers.Integers *)
status := I.Factor(360, f);                      (* f.count = 3: 2^3 3^2 5^1 *)
x := I.PowerMod(3, 1000000, 97)
```

| Returned directly | With a status, the result last |
| --- | --- |
| `GCD(a, b)`, `Jacobi(a, n)` | `LCM(a, b, r)`, `ExtendedGCD(a, b, gcd, x, y)` |
| `AddMod(a, b, m)`, `MulMod(a, b, m)`, `PowerMod(base, exponent, m)` | `InverseMod(a, m, r)`, `ChineseRemainder(remainders, moduli, count, x, modulus)` |
| `IsPrime(n)`, `IsSquare(n)` | `NextPrime(n, p)`, `PreviousPrime(n, p)`, `Sieve(from, flags)` |
| `Totient(n)`, `Moebius(n)`, `DivisorCount(n)` | `Factor(n, factors)`, `Divisors(n, list, count)`, `DivisorSum(n, r)` |
| | `Power(base, exponent, r)`, `Root(n, degree, r)`, `Factorial(n, r)`, `Binomial(n, k, r)` |

- **Nothing overflows on the way.** `MulMod` and `PowerMod` take any INTEGER and any
  modulus up to 2^63 - 1. A result that does not fit gives `TooLarge`.
- **`IsPrime` is certain** for every INTEGER, not only probable. It rests on a published
  bound: no composite below 3.18e23 passes the test of Miller and Rabin for all of the
  first 12 primes (Sorenson and Webster, 2015).
- **`Factor` takes any INTEGER from 1 on.** The same number always takes the same steps.
- **`Root` rounds down**, exactly. `Jacobi` serves even and negative n too, as extended by
  Kronecker. The moduli of `ChineseRemainder` may have divisors in common.
- **`Sieve`** takes any stretch up to 2^63 - 1. Far up, a short stretch is tested number by
  number, because that is faster there.

Three mistakes trap, as `n MOD 0` does: a modulus below 1 for `AddMod`, `MulMod` and
`PowerMod`, a negative exponent for `PowerMod`, and `GCD` of the least INTEGER with itself
or 0, which is 2^63.

```oberon
status := R.SquareRoot(2, 7, x);                 (* R := Numbers.Residues. 3, for 3 * 3 MOD 7 = 2 *)
status := R.PrimitiveRoot(17, g);                (* 3 *)
status := R.Logarithm(3, 13, 17, x)              (* 4, for 3^4 MOD 17 = 13 *)
```

- **`SquareRoot(a, p, root)`** takes a prime p, and `PrimitiveRoot(m, root)` and
  `Order(a, m, order)` any modulus up to 2^63 - 1. Each gives the least answer, or
  `Undefined` if there is none.
- **`Logarithm(base, value, m, exponent)`** takes any modulus too, and base and m may have
  divisors in common. Its time grows with the square root of the largest prime that divides
  the order of the base. If that prime is beyond `MaxPrimeFactor`, 1e15, it gives `TooLarge` instead.

`NearestFraction.Find(x, largest, above, below)` finds the fraction nearest to a REAL among
all with a denominator up to `largest`. For pi and 10 that is 22/7, for pi and 1000 it is
355/113. It returns a status.

## Exact and discrete mathematics

This program shows that six people always include three who all know each other or three who are all strangers.

```oberon
MODULE Main;
IMPORT Formula := Numbers.Formula, SAT := Numbers.SAT, Proof := Numbers.Proof, List := Numbers.List, Text, Console := IO.Console;

PROCEDURE Know(VAR f: Formula.Formula; a, b: INTEGER): INTEGER;
RETURN Formula.Variable(f, Text.FromInt(a) + " knows " + Text.FromInt(b))
END Know;

PROCEDURE main(): INTEGER;
VAR f: Formula.Formula; three, none: List.List; answer: SAT.Answer; a, b, c, at: INTEGER;
BEGIN
  FOR a := 1 TO 6 DO FOR b := a + 1 TO 6 DO FOR c := b + 1 TO 6 DO
    three := none; List.Add(three, Know(f, a, b)); List.Add(three, Know(f, a, c)); List.Add(three, Know(f, b, c));
    Formula.NotAll(f, three);                  (* not three friends *)
    Formula.Clause(f, three)                   (* not three strangers *)
  END END END;
  ASSERT(SAT.Solve(f, answer) = SAT.Unsatisfiable);          (* there is no way *)
  ASSERT(Proof.Check(f, answer.proof, at) = Proof.Ok);       (* and this is the proof, checked by other code *)
  ASSERT(Console.PrintLine("Six are enough.") = 0)
RETURN 0
END main;
END Main.
```

The variables here have names. You can also take them from `Formula.NewVariable`, or use numbers of your own: then `Declare(f, count)` them first,
as `AtMostOne` and the other counting procedures take the next free numbers for themselves.

[examples/ramsey](examples/ramsey/Main.ob) goes on from there. [examples/cases](examples/cases/src/Main.ob) solves a harder formula in cases, and can be stopped and started again.

### Limits

These follow from how a value is kept:

| What | At most | Because |
| --- | --- | --- |
| variables to split by in `Cases` | 62 | the number of cases, 2^n, is an `INTEGER` |
| member of a `BitSet` | 9,223,372,036,854,775,806 | the count of the members is an `INTEGER` |
| vertices of a graph | 2,147,483,647 | they are numbers of 32 bits in the tables of this library; memory ends long before |
| vertices in a search of `Clique` or `Symmetry` | about 50,000, or 40,000 that are connected, then `TooLarge` | a bit for each pair, in 1 GB; set `limits.memory` for more |
| vertices in a `Catalogue` | 4,096, then `TooLarge` | nobody gets near it: each order is made from all graphs of the one before |
| variables of a `Formula` | 1,073,741,822 | the solver points to `x` and to `-x` with 32 bits |
| numbers in the clause store of `SAT`, a clause of n literals takes n + 4 | 2,147,483,647, then `TooLarge` | as above; this is 8 GiB |
| splits above each other in a `Certificate` | 1,000,000 | each keeps a row in memory; a search that goes so deep has no end |
| power of a variable | 1,000,000,000 | a power is kept in 32 bits; this is a round number below that |

If the computer has no more memory while a graph, a set or a list is made or changed, the program stops, as it does for a `STRING`. The solver
and the searches answer `NoMemory` instead, unless it is a proof or a certificate that cannot grow: then the program stops too.

`Optimum` is exact, so it is meant for programs of up to some hundred variables and constraints. The more terms stand in a constraint, the
longer it takes.

[LIMITS.md](LIMITS.md) gives the reason for the others. These are not solved yet. [TODO.md](TODO.md) says what would replace each of them:

| What | Up to now at most |
| --- | --- |
| literals and clause ends of a `Formula` | 268,435,456 |
| variables of a `Formula` that have a name | 16,777,215 |
| variables and constraints of a `Program` | 4,096 and 65,536 |
| variables of a formula whose proof `Proof` and `Cases` can check | 67,108,863, then `TooLarge` |
| lines that `Breaking` adds to a proof | 20,000,000 |
| variables in one polynomial computation | 4,096, then `TooLarge` |
| degree of a polynomial that is factored, or whose roots are found | 2,097,151, then `Unfinished`; time ends long before |
| factors of a polynomial, also by a prime number | 262,144, then `Unfinished` |
| operations inside each other in a formula | 1,000 |

### What you can check

| Answer | What proves it |
| --- | --- |
| a formula has a model, or none | the model, or a DRAT proof for `Proof.Check` or another checker |
| a clique, a colouring, a renaming | itself |
| the best point of a program | factors or a tree for `Certificate.Check` |
| a common divisor in one variable | two divisions and the numbers of `Algebra.ExtendedGCD` |
| factors and roots | `Factors.Product`, and the signs at both ends |
| a Groebner basis | cofactors for `Groebner.Check` |

These rest on this library being right: that two graphs are different, that a catalogue is complete, that no clique is larger,
and that a factor cannot be split.

## Accuracy

Accuracy of the numeric functions is measured against a second program that computes with 80 digits or more and shares no
code with the library. One ulp is the distance between neighbouring REALs at the exact value, and correct rounding means at most 0.5.

- **Functions of numbers and distributions** were off by 0.5000 ulp at most at random points, many of them where a function is hard.
- **The tests allow 0.51 ulp**, except beside a few zeros, where terms cancel, and for p values.

[docs/ACCURACY.md](docs/ACCURACY.md) has the table, those exceptions, and how to repeat the measurements. For matrices, integrals and other
results found by steps see [docs/LINEAR.md](docs/LINEAR.md).

Checked on macOS arm64 and Linux x86-64 with Oberon 1.2.0 and 1.3.1. On macOS, 1.2.0 with `-O` may stop with
`undefined symbol: _memset_pattern16`. Then add `-lSystem`. Oberon 1.3.0 and 1.3.1 do not need it.

## Speed

Accuracy comes first here, and that costs time. The time of a Bessel function grows with its order, and that of an exact test with
the number of values.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-math.git
cd oberon-math
gritpack sync
oberon run --member tests
```

That runs the first test program, `tests/src/Main.ob`. Each other folder in `tests` with a `Main.ob` holds one more. To run
one of them, put it in that place, and for some also the module `Rows` or, from `examples/cases/src`, `Search`. Where a folder
also has a `stops.txt`, a wrong call has to stop the program: `tests/stops.sh` starts it once for each call in that file and
looks at how it ends. `tests/memory.sh` starts `linear-memory` with little memory. To run them all:

```sh
cp tests/rows/Rows.ob examples/cases/src/Search.ob tests/src/
case $(uname) in Darwin) link=-lSystem skip=linear-memory;; *) link= skip=src;; esac
for t in $(ls tests/*/Main.ob | grep -v -e tests/src -e tests/$skip); do
  heap=; [ "$t" = tests/discrete-memory/Main.ob ] && heap=--heap-size=8M
  cp "$t" tests/src/Main.ob
  oberon build --quiet --release --member tests $heap $link -o tests/program &&
  if [ "$t" = tests/linear-memory/Main.ob ]; then sh tests/memory.sh tests/program
  elif [ -f "${t%Main.ob}stops.txt" ]; then sh tests/stops.sh tests/program "${t%Main.ob}stops.txt"
  else tests/program
  fi || echo "$t failed"
done
rm -f tests/src/Rows.ob tests/src/Search.ob tests/program; git checkout tests/src/Main.ob
```

Exit status 0 means that a test passed. The loop names every test that failed, and the lines before say where. Some tests
print what they measured, and `discrete-sizes` prints four assertions that it provokes itself. All of them together can take
half an hour. On macOS the loop leaves out `linear-memory`, which needs a limit that only Linux has, and adds `-lSystem`, which
Oberon 1.2.0 needs there. `tests/tools/reference` makes the
reference values from exact fractions.

## Not supported

Complex arguments of the special functions, Bessel functions of fractional order, and quad-precision results.
Wavelets, adaptive filters, and Chebyshev filters other than low-pass.
Square roots modulo a number that is not a prime. See [TODO.md](TODO.md).

## Learn more

- [oberonlang.org](https://oberonlang.org) teaches the language and has its reference.
- [gritpack.org](https://gritpack.org/install/) explains the package manager.

## Licence

[MIT](LICENSE).
