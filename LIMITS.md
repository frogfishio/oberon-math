# Limits

What stands in for something better is in [TODO.md](TODO.md). Here are the numbers that were chosen, in five parts: what a caller can meet; tries and
tolerances that decide a status; defaults and other limits that have a name of their own in the code; numbers chosen for speed or memory; and numbers
that follow from something else. Where nobody wrote down why it is this number, the entry says so. Such a number is an open question, and no requirement.

# What a caller can meet

## largest-table
- Value: 34359738368
- Why: so many REALs take 256 GB, more than a computer has for one table. A size beyond that, such as 1000000 by 1000000, is a mistake in
  a program and is refused at once. Without the limit the program would fill the memory page by page before it fails.
- At the limit: `Matrix.Zero` and other calls that make a matrix stop the program and say so, as for an index that is not there. `Parse`,
  `Sparse.Finish`, `Sparse.ToDense` and all others with a status answer `TooLarge`.

## parts-of-the-largest-table
- Value: 4294967296, 8589934592, 1717986918
- Why: these follow from `largest-table`. Some work holds a table with several lines, each as long as the input: 8 for a curve and for a transform of any
  length, 4 for the roots of a polynomial, 20 numbers for each panel of an integral. So the input can have an eighth, a quarter or a twentieth of the
  largest table.
- At the limit: `Interpolation` and `FFT` answer `TooLarge` at once, and so does `Polynomial.Roots`. In `Quadrature` the calls run out long before.

## closer-look
- Value: 759, 1518
- Why: when an integral was 0 at every first place, the function is asked at 759 distances on each side without an end, from 1e-30 to 1e30
  (times the end, if that is above 1), each a fifth further than the last. A bell curve is above 0 up to 38 deviations from its middle, so one of 1/400 of its distance is always
  met. A peak that is 0 outside of its width is met for certain if that is a fifth of its distance.
  Steps half as long would find one of 1/800, and cost every function that is 0 a second as many calls.
  Beyond 1e30 a peak is
  hardly a real problem.
- At the limit: a narrower peak is missed, and `Integrate` answers `Ok` with `size` = 0. Its text says so. Without both ends there are 1518 distances. A finite range is asked at 1000 places.

## what-an-integer-holds
- Value: 9223372036854775807, 15, 20
- Why: an `INTEGER` has 64 bits, so the first is the largest one, 2^63 - 1. The product of the first 15 primes is 6.1 * 10^17, and that of the first 16 is
  above the largest `INTEGER`, so none has more than 15 different prime factors. 20! is 2.4 * 10^18, and 21! is above it.
- At the limit: the calls of `Integers` answer `TooLarge` where a result does not fit. No number needs more than the 15 places in `Factors`.

## largest-population
- Value: 1000000000
- Why: a stopgap, see TODO.md. The tails of `Hypergeometric` are sums that grow with the square root of the population, and (draws + 1) (marked + 1)
  must fit into an `INTEGER`: for this many it is 10^18, and for ten times as many it would not fit.
- At the limit: `Distributions.Hypergeometric` answers `InvalidRange`, and `Tests.Fisher` answers `TooLarge` for a table with a larger total.

## order-of-a-bessel-function
- Value: 1000000
- Why: a stopgap, see TODO.md. The time grows with the order, and the calls have no status and no limit of steps.
- At the limit: `Bessel.J`, `Y`, `I` and `K` give a NaN.

## periods-of-an-elliptic-function
- Value: 1.0E+15
- Why: `sn`, `cn` and `dn` need to know where in its period an argument lies. The period is known to 32 digits. After so many periods only some 17 of them
  are left for the place, as many as a `REAL` has.
- At the limit: the result is a NaN.

## prime-factor-of-an-order
- Value: 1000000000000000
- Why: a stopgap, see TODO.md. `Logarithm` takes time as the square root of the largest prime in the order of the base.
- At the limit: `Residues.Logarithm` answers `TooLarge` when it comes to such a prime.

## column-sum-of-an-exponent
- Value: 3.5184372088832E+13
- Why: this is 2^45. The matrix is halved until its exponential is a short sum, and the result is squared as often. It is computed with some 104 binary digits, and
  each squaring can double the relative error. After the 48 squarings for this number 56 digits are left, and a `REAL` has 53.
- At the limit: `Spectrum.Exponential` answers `TooLarge` at once.

## ripple-of-a-filter
- Value: 3000.0
- Why: the formula needs 10^(ripple / 10), and the largest `REAL` is about 10^308.
- At the limit: `Signal.ChebyshevLow` answers `InvalidRange`.

## attenuation-of-a-filter
- Value: 400.0
- Why: taps are `REAL`s, and their rounding alone leaves about 10^-15 of the full gain, which is 300 dB. A design for more would be tried with more and more taps
  and could never pass its check.
- At the limit: `Signal.FirLow` answers `Unsound` at once. Between about 300 and 400 dB it answers the same after it has tried.

## names-in-a-formula
- Value: 16777215
- Why: a stopgap, see TODO.md. A place in the hash tables has 24 bits for the number of a name, counted from 1. Variables without names are not concerned.
- At the limit: `Formula.Variable` stops the program.

## power-of-a-variable
- Value: 1000000000
- Why: a power is kept in 32 bits, which hold 2147483647. This is a round number below that, and the sum of two such powers still fits into 32 bits.
- At the limit: `Algebra`, and what rests on it, answers `TooLarge`.

## steps-before-a-value
- Value: 1000000
- Why: `Expression.Real` and `RealAt` simplify a formula before they compute, so that sin(pi) is 0 and not 1e-16. A million steps end within a second, and nobody who asks for a
  number should wait for longer than that.
- At the limit: nothing fails. The formula is computed as it was written.

## steps-of-a-search
- Value: 200000000
- Why: the time of a search in a graph can double with each vertex, so without a limit a call might never come back.
  Nobody wrote down why it is this number and not another one.
- At the limit: `Clique` and `Symmetry` answer `Unfinished`. `Clique` gives the best that it has found. The caller can allow more with `limits.steps`.

## steps-of-a-program
- Value: 250000000
- Why: a search for whole values can last for years. So many steps take about a minute on a computer of 2026.
- At the limit: `Optimum` answers `Undecided` with the reason `StepLimit`. The caller can allow more with `limits.steps`.

## steps-of-a-check
- Value: 10000000000
- Why: without a limit a call might never come back. In `Proof` a step looks at one clause: 1.2 million characters of proof for eight pigeons in seven holes took
  14.8 million steps. In `Catalogue` a step is one pass over one row of a graph. Nobody wrote down why it is this number.
- At the limit: `Proof.Check` and `Catalogue.Extend` answer `Unfinished`, and the catalogue is as before. The caller can allow more with `limits.steps`. `Cases` and
  `Breaking` check with this limit and cannot be told another one: `Cases` answers `Unfinished` or `LastUnfinished`, and `Breaking.Solve` is undecided because of `ProofLimit`.

## taps-of-a-filter
- Value: 1048576, 0.5
- Why: the time and memory of a design in `Signal.FirLow` grow with the taps, and a small width asks for any number of them without
  a warning. A million taps also mean a million products for each sample. Beyond that, a mistake in a unit, such
  as a width in kHz, is likelier than a wish.
- At the limit: with 2 n + 1 taps, n is compared with 0.5 times the number. `FirLow` answers `TooLarge` at once, from the estimate that it begins with, and leaves the filter as it was. A design below
  it can end with a few more taps. A user loses very narrow transitions at a high rate: with 60 dB, those below about 1/277000 of the rate.
  `Signal.FromTaps` takes any number of taps made elsewhere.

## largest-count
- Value: 9007199254740992
- Why: this is 2^53. From there on a `REAL` does not tell every count from the next, and the formulas compute with counts as REALs.
- At the limit: `Distributions.Binomial` answers `InvalidRange` for more trials, and `Tests.GoodnessOfFit` and `Tests.Independence`
  answer `TooLarge` for a table with a larger total.

## exact-tests
- Value: 100, 8, 1000, 200, 1000000, 2000
- Why: the time and memory of an exact p grow with a power of the number of values, so there has to be an end. These numbers are chosen.
  The numbers are, in this order: values in both samples of
  `MannWhitney`, or values in the smaller one together with those in both; pairs of `Wilcoxon`; products of both lengths in
  `KolmogorovSmirnovTwo`; values of `KolmogorovSmirnov`.
- At the limit: nothing fails. p comes from an approximation, `exact` in the result is `FALSE`, and the README says how far it can be off.

## values-in-a-rank-test
- Value: 3037000499
- Why: the ranks of n values add up to n (n + 1) / 2, and are kept doubled so that ties have whole ranks. Beyond this n the sum does
  not fit into an `INTEGER`, and p would be wrong without a warning. So many values take 24 GB, and the copy as much again.
- At the limit: `MannWhitney`, `Wilcoxon`, `ShiftInterval`, `PairedShiftInterval`, `KolmogorovSmirnov` and `KolmogorovSmirnovTwo` answer
  `TooLarge` when both samples together, or the pairs, are more. The t tests and the tests of variances have no such limit.

## unknowns-of-a-search
- Value: 64
- Why: nobody chose it. `Minimum` and `Fitting` keep their numbers in arrays of this size. A search of `Minimum` takes 50 KB of stack and 66 KB of heap for them, and a fit 47 KB of stack
  besides its heap (compiled by Oberon 1.3.1 on arm64). Kept until somebody needs more: a search takes all second derivatives from differences, so the calls
  grow with the square of the unknowns, and 64 of them took 60,000 calls for a simple bowl. The caller cannot choose it, for an array in Oberon has a fixed size. A larger number, or tables in its place, would break no program. The memory of a search grows with the square: some 0.4 MB for 128 unknowns and 1.6 MB for 256, stack and heap together.
- At the limit: `TooLarge` with 65, and the function is not called.

## equations-of-a-path
- Value: 256
- Why: nobody chose it. `Differential` keeps states in arrays of this size: 67 KB of stack and 63 KB of heap for a call (compiled by Oberon 1.3.1 on arm64). That is too few for heat or waves that are cut into many lines. Kept until somebody needs more. The caller cannot choose it, for
  an array in Oberon has a fixed size. A larger number, or tables in its place, would break no program. The memory grows in proportion: 0.5 MB for 1,000 equations, stack and heap together.
- At the limit: `Start` answers `TooLarge` with 257.

## new-variables-of-a-proof
- Value: 16000000
- Why: a proof may name variables that the formula does not have, and the checker keeps 32 bytes for each number up to the highest one.
  Without a limit a text of ten characters, `67000000 0`, would claim 2 GB. With this one it is 0.5 GB. The proofs of `SAT`
  name no new variables at all, and those of `Breaking` some for each swap.
- At the limit: `Proof.Check` answers `Syntax` and says where. The limit counts from the last variable of the formula, so that a formula
  with more variables than this still has its proofs checked, up to the 67,108,863 of `tables-of-the-checker`.

## tables-of-the-checker
- Value: 16384, 8192
- Why: a stopgap, see TODO.md. `Proof` keeps its numbers in tables of 8,192 pages with 16,384 each, 134,217,728 together, or 512 MB. The pages come as they are needed, but the list of
  the pages stands in the table. One table has two numbers for each variable and two more, so a formula can have 67,108,863 variables. Another one has the literals of all clauses and five numbers for
  each, 134,217,727 at most. The place of deleted clauses is not used again.
- At the limit: `Proof.Check` answers `TooLarge` if the formula alone does not fit, before it asks for the table, and `Unfinished` if the proof does not fit next to it.
  `Cases` and `Breaking.Solve` say the same. A model needs no checker and is found all the same.

## variables-of-a-formula
- Value: 1073741822
- Why: the solver keeps a place for `x` and one for `-x`, and points to it with 32 bits. With 64 bits every table would take twice the
  memory. A formula with so many variables needs more than 50 GB in the solver.
- At the limit: `Declare`, `NewVariable`, `Variable`, `Clause` and the calls that add variables stop the program and say so. `DIMACS.Parse`
  answers `TooLarge`.

## length-of-a-formula
- Value: 268435456
- Why: a guard for the memory, no need of the method. So many literals take 2 GB in the formula, 8 bytes for each, and more than that again in the solver, and no formula near that
  length was ever run here. Without a limit a loop that adds clauses by mistake would fill the memory first. Nothing that we know of breaks above it, by reading: a list and a `BYTES`
  count with 64 bits, and `SAT` and `Breaking` answer `TooLarge` when their own tables are full, at 2^31 - 1 numbers. The checker of proofs is full earlier, see `tables-of-the-checker`.
- At the limit: every call of `Formula` that writes clauses stops the program. `Formula.Length` tells beforehand, and its text says how much each call adds. `DIMACS.Parse`
  answers `TooLarge` at its own limits, which cannot be higher. `Cases` and `Breaking.Sort` answer `TooLarge` if their own clauses do not fit.

## numbers-in-a-table-of-the-solver
- Value: 2147483647, 33554432
- Why: the first is what 32 bits can point to, 8 GB. The second is a choice for speed: so many numbers have a table of their own, and only
  what is beyond goes through a second one.
- At the limit: `SAT`, `Cases` and `Breaking` answer `TooLarge` at 2147483647. Nothing happens at 33554432.

## variables-to-split-by
- Value: 62
- Why: `Cases` numbers its 2^n cases with an `INTEGER`.
- At the limit: `Cases.Start` stops the program and says so.

## vertices-of-a-graph
- Value: 2147483647
- Why: the tables of this library number things with 32 bits. A graph takes memory for its edges only, but every answer about all vertices,
  such as a colouring, has a number for each. With so many vertices that is 16 GB before the first edge.
- At the limit: `Create` and the other calls that make a graph stop the program and say so. `Graph6.Parse` answers `TooLarge`.

## memory-of-a-search
- Value: 1073741824
- Why: `Clique` and `Symmetry` keep a bit for each pair of vertices, several times over. A short text can name a graph with a million vertices,
  and without a limit a search would then fill the memory of the computer. 1 GB is what a computer with 8 GB can give without
  harm to other programs. It is enough for 40,000 connected vertices in `Symmetry`, which searches part by part, and for 46,000 to 65,000 in `Clique`. With 4 GB they would be only twice
  as many, for the memory grows with their square.
- At the limit: `TooLarge`, and nothing else changes. The caller can allow more with `limits.memory`.

## vertices-of-a-catalogue
- Value: 4096
- Why: to extend a catalogue is to try, for each of its graphs, the ways to join one vertex more. The largest catalogues that anybody has made
  have some 40 vertices. Even the catalogue of graphs without edges, one of each order, has to go through 4,096 orders to get here.
- At the limit: `Extend` answers `TooLarge`, and the catalogue is unchanged.

## member-of-a-set
- Value: 9223372036854775806
- Why: `Count` answers with an `INTEGER`. A set with every number from 0 to this one has as many members as the largest `INTEGER` says. One
  number more could not be counted. Memory ends long before, for a range takes 8 bytes for 64 members.
- At the limit: `Include`, `IncludeRange` and `Exclude` stop the program, as `INCL` does. `Contains` says that the number is not a member.

## levels-of-a-formula
- Value: 1000
- Why: time, and then the stack. The work of `Differentiate` grows with the third power of the levels, for each level is simplified again
  with all that is below it. For a deep formula such as `x (1 + x (1 + ...))`, as polynomials are written to compute them, or
  `1/(x + 1/(x + ...))`, it can end with `Unfinished`. More levels would give formulas that can be printed, but not worked with.
  All work on formulas is recursive. Six kinds of formula at this limit went through every operation with a stack of 8 MB in a debug
  build, where 4 MB were too little, and with 2 MB in an optimized one, where 1 MB was too little. A program that is started with a smaller
  stack can stop with "stack exhausted". Oberon code runs on the one thread of the program, so no other stack counts.
- At the limit: `Parse`, `Substitute` and every call whose result would be deeper answer `TooLarge`. Parentheses alone are not levels.

## polynomials-of-a-basis
- Value: 1048576
- Why: time. Each new polynomial is held against all that are there, so a million take 5 * 10^11 comparisons.
  The table of pages for this many takes 8 KB in each run, used or not; a larger number
  would make it larger for everybody.
- At the limit: `Basis`, `BasisWithin`, `BasisWithCofactors`, `Reduce` and `Check` answer `Unfinished`. The limits on steps and terms end
  a run earlier in practice.

## variables-of-a-polynomial
- Value: 4096
- Why: time and memory that no limit counts. Every computation holds a table of the places of the names, 16 kB for this many, and most methods go
  through all terms once for each variable. It is
  also the limit of `Program`, for the same number of names.
- At the limit: `TooLarge` from `Algebra`, `Groebner` and everything that reads or joins polynomials.

## common-divisors-inside-each-other
- Value: 400
- Why: the stack. A common divisor is found by way of others in fewer variables, and each of those calls holds some 3 kB until it ends. 400 of
  them take little more than 1 MB of the 8 MB that a program has.
- At the limit: `Unfinished`, as when the steps are used up.

## degree-by-a-prime
- Value: 2097151
- Why: time. A product or a quotient by a prime takes the square of the degree. A product of two polynomials of half this degree takes 1.4 * 10^11 steps, and
  `Defaults` allows 10^8. Faster products are in TODO.md; with them this number can grow.
- At the limit: `Factors` and `Roots` answer `Unfinished`. `GCD` needs such a proof only if what is left of both
  polynomials has so high a degree, and then answers `Unfinished`.

## splits-above-each-other
- Value: 1000000
- Why: each split on the way to a leaf adds a row to the table of `Optimum`, of 2 KB or more, and every exchange looks at all rows. So
  the work grows with the square of the depth: 1,501 splits take 2.8 * 10^7 steps. A million
  would take 10^13, where `Defaults` stops after 2.5 * 10^8 steps, at a depth of about 4,500. A search that goes so deep is one that never ends, because a
  variable has no bounds. The number is also the size of the table of tables in which the splits stand.
- At the limit: `Optimum` answers `Undecided` with the reason `DepthLimit`, and `Certificate.Check` answers `Malformed`.

## variables-and-constraints-of-a-program
- Value: 4096, 65536
- Why: a stopgap. `Optimum` has a cell for every variable in every constraint, also where the constraint does not name the variable. With both
  numbers at their limit these are 268 million cells, more memory than most computers have. Planned for 1.1: rows that hold only what is not 0.
  Then both limits go.
- At the limit: `Program.Parse` answers `TooLarge`. `Variable` and `Constrain` stop the program, as they do for a variable that is not there.

## conflicts-and-length-of-a-proof
- Value: 1000000, 200000000
- Why: the search for a model can take longer than anybody waits, and its proof all the memory there is. A character of a `STRING` takes 4 bytes in the
  program, so the second number is 800 MB, and up to 1.1 GB while it grows. In a file a character is one byte. Nobody wrote down why it is these numbers.
- At the limit: `SAT` answers `Undecided` with the reason `ConflictLimit` or `ProofLimit`. The caller can allow more with `limits`, or do without a proof.

## factors-of-a-polynomial
- Value: 4096, 64
- Why: time. The table for the factors has 64 pages with 4096 each, 262144 in all, and the one for the slow way has as many. They are put in order by looking at each once for every other one, which is
  7 * 10^10 comparisons for this many, and they are multiplied again to check them. Every call holds the list of the 64 pages.
- At the limit: `Factors` and `Roots` answer `Unfinished`.

# Tries and tolerances that decide a status

Where an entry says that the tests hold with half and with twice a number, that number alone was changed, and the tests of its module were run on an Apple M1. So nothing
that is tested hangs on its exact size. It is kept for that reason, and not because it is the best one.

## rounds-for-eigenvalues
- Value: 60, 15
- Why: an iteration has to end also on a matrix nobody has thought of. The turns of `Symmetric`, `SVD` and what rests on it settle in
  about ten rounds over all pairs, and the QR steps of `Values` and `General` in two or three for each eigenvalue. Double ones can take 25
  or so. Steps that stand still get another shift after each ten. After 15, a small element is measured by the whole matrix and not by
  its neighbours: beside a value 0 that occurs often those are only rounding. No matrix is known that needs 60 of either, but there is
  no proof that none does.
- At the limit: the status is `NotSettled`, and the results stay as they were.

## steps-of-a-correction
- Value: 100, 0.5, 4
- Why: `Linear` improves an answer until it settles, and goes on only while each step is at most half as large as the one before. The first 4 steps need not be, for only then an answer that is 0 at first has all its digits. The tests hold with 2 and with 8. 100 of them leave
  2^-100 of the first, which is as fine as the promise in docs/LINEAR.md. An iteration has to end in any case.
- At the limit: the last step decides, as it does before: `Ok` if it is small enough, else `Singular`.

## proof-of-an-inverse
- Value: 0.5, 0.25
- Why: `Linear` uses an inverse x of a only if the largest row sum of |I - x a| is below 0.5. Below 1 this proves that a has an inverse, and below a half each
  correction at least halves the error. The corrections of a least squares answer also go through the transposed inverse. They shrink while the condition is
  below 2^51, which is where the condition times 2^-53 is 0.25.
- At the limit: `Singular`. The gap is first computed as usual, and again with 32 digits before anything is refused.

## bases-of-a-prime-test
- Value: 12, 1681
- Why: a number that is not prime gives itself away to a base in the test of Miller and Rabin, or passes. None below 3.18 * 10^23 passes for all of the
  first 12 primes (Sorenson and Webster, 2015), and every `INTEGER` is below that. 1681 is 41 * 41: what is smaller and has none of the primes up to 37 as a
  divisor is a prime.
- At the limit: `Integers.IsPrime` is certain. More bases would only take time.

## accuracy-of-a-filter
- Value: 1.0E-15
- Why: a filter is only given out if its gain is that of the formula, with 1 as the full gain. The gain that is compared is a `REAL`, and
  1e-15 is a few of its last digits. The coefficients themselves are pairs with 32 digits.
- At the limit: the design answers `Unsound`, and the filter stays as it was.

## steps-that-gain-nothing
- Value: 20
- Why: `Minimum` can creep along where a function ends, one digit at a time. The radius of the search grows threefold with each good step, so 20 of
  them span nine powers of ten. If none of them gained more than rounding, more would not either. Of 5,331 searches with and without this limit 5,297 were
  the same to the last bit, and no `Ok` was lost.
- At the limit: `NotSettled` with the reason `Stuck`, and the best point.

## turns-of-a-search-in-a-range
- Value: 1000
- Why: every loop has to end. Each fourth turn of `Minimum.Between` cuts off a fifth of the range or more, so 800 leave less than 1e-18 of it, where the search ends.
- At the limit: it is never reached.

## ways-to-count-eigenvalues
- Value: 3, 2
- Why: to know that none is missing, `Sparse` counts the eigenvalues on one side of a number that must keep clear of all of them. Where there is a gap it tries
  two numbers in it with ordinary factors, and a third with factors of 32 digits. Before a group of equal ones there is only one number to try, first in the one way and
  then in the other.
- At the limit: `NotCounted`. The values are there with their errors.

## error-of-a-group-of-eigenvalues
- Value: 1.0E-9
- Why: docs/LINEAR.md promises that the errors in a group of equal eigenvalues are at most some 1e-9 of the largest eigenvalue. This number keeps the promise. No user has
  asked for it: an answer that is counted but less sharp could be given with its error.
- At the limit: the search goes on, and in the end the status is `NotSettled`, or `NotCounted` for a group.

## digits-of-a-guessed-divisor
- Value: 12000
- Why: a choice for speed. To find a common divisor of polynomials, a long number is first put for a variable, and the divisor is read from the digits of what comes out.
  13 pairs took the same time with 6,000 to 48,000 bits,
  within a quarter.
- At the limit: nothing that a caller sees. The divisor is found in the slower way.

## system-that-counts-as-singular
- Value: 1.0E-6, 1.0E+14
- Why: `Sparse.SolveWith` gives an error bound with each answer, and refuses one that is worse than 1e-6, as `Singular`. A condition of 1.0E+14 leaves a factor of 90 to the
  2^53 of a `REAL`, so that factors made with REALs still say something. Kept because the two never decided wrongly where the right answer was known: up to a condition of 1.4e13 all
  answers were `Ok` and right to the last digits, and at 6.1e14 the system was refused though the answer would still have been right. So the second number errs on the safe side.
- At the limit: `Singular`, and the answer stays as it was.

## corrections-of-a-sparse-answer
- Value: 0.25, 0.5, 5, 40
- Why: a correction below a quarter of the last digit changes nothing, and one that is more than half of the last correction shows that no more is gained. 40 of them leave 2^-40 of the first at most. The estimate of Hager and Higham, which
  looks for the largest effect, has at most 5 turns, as in LAPACK.
- At the limit: the answer is judged as it is, by a bound that does not depend on how it was found.

## rounds-of-an-iteration
- Value: 0.1, 8, 12, 1.0E-6, 100.0
- Why: `Sparse.Iterate` improves the answer in rounds. 12 rounds without halving the error of the system mean that no more is gained. An error that can be a tenth of the answer or more
  is called `Vague`. A system that cannot be proved to have an answer must also fit b itself, to 1e-6 or to 100 times the tolerance. The proof of the
  bound has 8 rounds. Measured: with 4 of them it is missing in one of the tests. All tests hold with half and with twice the value of each of the others, and with 16.
- At the limit: `NotSettled` with its reason, `Stuck` or `Vague`. Without the proof the error is infinite.

## inside-a-round
- Value: 1.0E-300, 1.0E-14, 1.0E-7, 1.0E-6
- Why: one round of `Sparse.Iterate` works with REALs and stops when it has gained 7 digits, for its own rounding hides more, and the next round begins with what is really left. It also stops when its next direction
  is only rounding, 1.0E-14 of a scaled one. A pivot below 1.0E-6 makes rough factors useless, and then they are left out. 1.0E-300 only keeps a division away from 0.
  Measured: the tests hold with half and with twice each value.
- At the limit: the next round. A bad choice costs steps, and is never taken for an answer.

## vectors-that-are-kept
- Value: 50
- Why: for a matrix that is not symmetric each step needs all vectors since the last restart, 408 MB for 50 of them and a million unknowns. Measured with flow around the middle of a plate, as steps for 25, 50, 100 and 200 vectors: 325, 200, 168 and 168 with n = 50 and c = 0.9,
  and with n = 100 and c = 0.3 no answer, 950, 500 and 383. There the point in row i and column j of n by n has 4 on the diagonal, -1 - w and -1 + w for the points before and after it in the row, and -1 - v and -1 + v
  for those in the column, with w = c (2 i - n) / n and v = c (n - 2 j) / n, both counted from 0, and the right side is drawn evenly between 0 and 1. Kept because 25 lose an answer, and because more take memory from everybody.
- At the limit: the search begins again from where it is. It can then need more steps than allowed: `Unfinished`, or `NotSettled`.

## digits-of-a-dense-answer
- Value: 8.673617379884035E-19, 9.094947017729282E-13, 1.0587911840678754E-22
- Why: 2^-60, 2^-40 and 2^-73. `Linear` corrects an answer until the next correction is 2^-60 of it, seven bits below its last digit. In a least squares problem the 32 digits of what is left over may move the
  answer by 2^-40 of its size at most, which leaves 12 digits, or where the answer is nearly 0 by a millionth of what the last digit of b does. The tests hold with half and with twice each.
- At the limit: the next correction, and in the end `Singular`.

## sweeps-for-roots
- Value: 500
- Why: every loop has to end. `Polynomial.Roots` moves all roots at once until they settle. The tests need 28 sweeps at most. The most that was seen is 37, for 1 + x + ... + x^200; (x - 1)^40 took 33.
- At the limit: `NotSettled`. What is found is judged afterwards by a bound of its own, so an `Ok` is never wrong for this reason.

## improvements-of-an-eigenvector
- Value: 1.0E-6, 0.001, 6
- Why: `Spectrum.General` checks each value and vector against the matrix, and improves those that fail. An improvement moves both to the nearest exact ones, and the tests hold with 3 of them as with 6. A vector with less than 0.001 of itself in the space that belongs to its value is replaced, and a value is only moved if that is by less than 0.001 of the matrix. `Spectrum.Symmetric` takes the
  way by three diagonals only for lines whose sizes are within 1.0E-6 of each other, for that way knows the digits of the largest only. The tests hold with half and with twice each.
- At the limit: `NotSettled`. The check decides and not the number of improvements.

## eigenvalues-of-a-sparse-matrix
- Value: 0.1, 1.0E-6, 2, 5, 8.0, 40
- Why: `Sparse.Eigenvalues` begins again with those vectors that are asked for and half of the others. A new direction is made at random, and one that lies within 1.0E-6 of those that are there
  is made again, 5 times at most. The number that is subtracted from the diagonal must not be an eigenvalue, and is moved up to 5 times. Vectors whose products add up to 0.1 or more are not
  perpendicular enough for the theorem of Kahan. Two values are apart if 8 margins of error fit between them, for the counting needs room on both sides. What was found is judged up to 40 times, for the loop has
  to end. The tests hold with half and with twice each of the others.
- At the limit: more rounds, or `NotSettled` and `NotCounted`. Whether a value is missing is counted, and does not rest on these numbers.

## integral-that-does-not-converge
- Value: 0.001, 0.01, 0.5, 0.97, 1.0E-9, 1.8, 20.0, 50
- Why: no finite number of values can tell whether an integral exists. `Quadrature` gives up when the panel at a pole was halved 50 times and never lost 3 percent of its weight. For the pole of 1 / x^p each half has 2^(p - 1) of the
  weight, which is 0.97 for p = 0.956. So this one is given up above that though it exists below 1. Measured: up to p = 0.95 the status is `Ok`, with an error that holds. With 25 halvings integrals that exist are given up in the tests.
  A panel with less than 1.0E-9 of the whole weight does not count, for it may lie beside a jump. The others say how an error is carried from a panel to its halves: from 0.001 and 0.01 of the last error on it has not vanished, below 20.0 times the
  rounding it is rounding, both halves are steep when they have 1.8 times the steeper one, and an integral cannot get better when half of its error comes from steepness. Measured: half or twice 1.8
  fails in the tests, and half and twice the others hold.
- At the limit: `NotSettled` with an infinite error, for an integral that may exist. An error that is too low cannot be ruled out: it is an estimate, and `Quadrature` says so.

## distances-for-a-slope
- Value: 3, 14, 20, 22
- Why: `Minimum` and `Fitting` find a slope from values at smaller and smaller distances. They begin with a tenth or a hundredth of the size, and 20, 14 or 22 of them end at 5e-15, 1e-15 and 2e-16 of it, where two places are the same `REAL`. So more would not
  find anything. They stop before when three distances in a row were worse than the best one, for from there on only rounding is seen. Measured: 7 in place of 14 make two of 400 errors too low, and
  the other tests hold with half and with twice each.
- At the limit: the best slope counts, with the error that was seen at it.

## noise-of-a-function
- Value: 0.1, 4.0, 8, 1.0E-8, 1.0E-3
- Why: what cannot be told from rounding must not guide a search. 8 values beside the best place, a few last digits away, show how large the rounding of the function is. Below 4.0 times that a slope or a change
  counts as nothing, as long as the rounding itself is small, 1.0E-8 of the value. Where nothing is known of it, a tenth of the largest curvature stands for it. In `Fitting` a parameter with 1.0E-3 of a direction that has no effect is undetermined. Measured: with 4 values an `Ok` is lost in one test,
  and with 16 another takes more calls than it may. The tests hold with half and with twice each of the others.
- At the limit: the reason in the result says so, `Level` or `Stuck`, or the status is `Undetermined`.

## radius-of-a-search
- Value: 0.25, 0.5, 0.75, 0.9, 0.95, 1.0E-4
- Why: a step of `Minimum` and `Fitting` stays within a radius. If the function falls by less than a quarter of what was foretold, the radius gets smaller, above three quarters it gets larger, and a step that gains 1.0E-4 of it is
  taken. Such numbers are usual for searches with a radius, and theory asks only that they lie between 0 and 1. A step that is too small for the values to judge is taken while each is below 0.9 of the last one.
  0.95 bounds how slowly the steps still to come may get smaller, so that they are at most 20 times the last. Measured: when the radius falls to a half and not to a quarter one error is too low, and with 1.5 in place of 0.75
  an `Ok` is lost. A fit without an answer ends as `Ok` or in another place when these two are changed. The tests hold with half and with twice the others.
- At the limit: the search goes on with another radius. The place where it ends is judged by its slope and curvature.

## turns-for-a-radius
- Value: 100
- Why: `Region.Step` looks for the step whose length is the radius. A turn divides the shift by 1000 or halves its range, which ends at a millionth. 30 halvings are enough for that, and the 70 other turns
  reach over 210 powers of ten.
- At the limit: the end of the range counts where the step lies within the radius: a step that is shorter than it could be.

## end-of-a-search
- Value: 1.0E+60, 1.0E+300, 0.01, 100.0, 1.0E-3, 1.0E-6, 1.0E-10
- Why: a function that has fallen below -1.0E+300, or a place 1.0E+60 away, means that there is no least value: `REAL`s end soon after, and the square of 1.0E+60 has to stay one. Slopes that a caller gives are compared with those found
  from values, and contradict them if they differ by a thousandth, and by 100 times the error, where that is below a hundredth. A search has arrived if its next step is below 1e-6 of each variable, or 1e-10 of the largest one.
  The tests hold with half and with twice the numbers in these bounds.
- At the limit: `NotSettled` with the reason `Endless` or `Away`, or `Contradiction`.

## next-step-of-a-path
- Value: 0.1, 1.01, 5.0, 1.0E-13, 1.0E-4, 1.0E+10
- Why: the error of a step of `Differential` goes with the fifth power of its length, so 0.9 / x^(1/5) is the factor for the next one if the last had x times the error that is allowed. The factor stays between 0.1 and 5.0. It is above 5.0 for each x below 1.0E-4, and below
  0.1 for each above 1.0E+10, where the power need not be taken. The last step may be a hundredth longer, which makes its error 5 percent larger, and saves a tiny one. An element 1.0E-13 of the largest one, 450 times the last digit of that, need
  not be more precise than this. A look ahead is trusted for sizes that two paths agree on to a tenth. Measured: with half or twice the numbers of the factor the estimated error is too low by more than a hundredth of the tolerance in some
  of the tests, or a path does not end. The others hold.
- At the limit: a shorter or a longer step. The error of the path is an estimate from two paths, and does not rest on the length of the steps alone.

## widening-a-range
- Value: 100
- Why: each step of `Zeros.Widen` makes the range 2.6 times as long. 100 of them reach from 1 to 3e41, further than a problem in the world has units for.
- At the limit: `SameSign`, and the range stays as it was. For a zero further away the caller begins with a longer range.

## jump-or-zero
- Value: 17592186044416, 1024.0
- Why: beside a zero a function is much smaller than some way off, and beside a jump or a pole it is not. `Zeros` looks 2^44 places further, 1/256 of x. A simple zero is 2^44 times as small as the
  value there, and one like that of the k-th root of x is 2^(44/k) times as small. That is more than 1024.0 up to k = 4. Measured: the zero of a third root is found, that of a sixth is taken for a jump.
- At the limit: a zero steeper than that of a fourth root is taken for a jump. The status says so, and the place is right.

## walks-of-a-logarithm
- Value: 8
- Why: `Residues.Logarithm` walks at random through the powers until it meets a place again. A walk has 64 sqrt(q) steps, q being a prime above 1000. A random walk meets itself before 21 sqrt(q) different places but for a
  chance of 1e-96, and is seen to do so within three times as many steps. One in q such meetings tells nothing, and only then the next walk begins. That all 8 tell nothing has a chance below 1e-24.
- At the limit: `TooLarge`. Nothing wrong is given out.

## bits-of-an-exact-fraction
- Value: 2000
- Why: `Expression.Real` works with exact fractions as long as they are short, and with a lower and an upper bound of the value from there on. Fractions grow with each operation, and the time with them. A `REAL` has at most 1,074 bits below the point or 1,024 above it, so
  a fraction with 2000 bits holds a sum or a product of ordinary ones.
- At the limit: the bounds go on. Where they are too far apart to decide something, such as whether a divisor is 0, the status is `Inexact`.

## lines-of-a-sorted-proof
- Value: 20000000
- Why: a proof of `Breaking` is one `STRING`, with 4 bytes for each character, and the program stops if it cannot grow. A line has 16 to 20 characters for 6 and 7 holes, and more in larger formulas, so 20,000,000 lines take at least 1.3 GB, and up to twice that while
  the text grows. This guards the memory of a usual computer. It can go when a proof is given out in parts.
- At the limit: `Sort` answers `TooLarge` before anything is written. Holes for 20 pigeons need 727,680 lines, 60 are refused.

## size-of-a-dimacs-text
- Value: 1000000, 10000000, 50000000
- Why: defaults for a text from somebody else, which a caller can change with `ParseWithin`. They are chosen: large for a formula that people use, and still a size that a usual computer can hold.
- At the limit: `Parse` answers `TooLarge` and says where.

## steps-of-an-operation
- Value: 100000000
- Why: a default that a caller can change. So many steps take less than a minute, after which a program should say something. The million terms that belong to it take 100 MB.
- At the limit: `Unfinished`, and the results stay as they were. The same call with higher limits goes further.

# Defaults and limits with a name of their own

The code gives each of these numbers a name in one place and uses the name in another, so where it is used the number itself is not seen. Five are defaults
that a caller can change, and two are not.

### calls-of-a-function

1000000. `Quadrature`, `Minimum` and `Fitting` ask a function of the caller, and some never settle: an integral that is infinite, a search that creeps, or
values that are all noise. A million calls of a plain formula take a second or less, and for a fit to 100 points a second or two.
At the limit the answer is `Unfinished`, with the best result so far. The caller can allow more with `limits.calls` and the calls that end in `Within`.

### steps-of-a-path

50000. `Differential` would not come back for equations that are stiff or chaotic. The number is chosen low, so
that such a mistake shows soon. At the limit the answer is `Unfinished`. The caller can allow more with `limits.steps`.

### steps-of-an-iteration

20000. `Sparse.Iterate` and the search for eigenvalues can creep, and without a limit a call would not come back. A plate with 200 by 200 points takes 1583
steps. Nobody wrote down why it is this number. How long so many take depends on the matrix, and nothing looks at that: a stopgap, see TODO.md.
At the limit the answer is `Unfinished`, with the best that was reached. The caller can allow more with `limits.steps`.

### room-for-factors

64000000. So many elements in the factors of a sparse matrix take 1 GB. Factors can fill up far beyond the matrix, and without a limit a call
could take all the memory there is. The elements are counted before room is taken.
At the limit `Solve`, `Prepare`, `Lowest`, `Highest` and `Near` answer `Unfinished`. The caller can allow more with `limits.fill` and the calls that end in
`Within`.

### digits-of-an-iteration

1.0E-12, the tolerance of `Sparse.Iterate`. It is how well the answer must fit the system, and not how many digits are right. Kept because it was reached
with every plate and flow that was tried, and leaves four digits to the rounding: with a tolerance of 1e-16 some of them still ended.
Where it is not reached the answer is `NotSettled` or `Unfinished`, with the best x. How well it fits is in `backward`.

### least-exact-p

2.2250738585072014e-308, the least normal `REAL`. Below it there are fewer than 53 bits, and none at all below 5e-324. A p down there has lost digits, or is 0
although the chance is not. No caller can change it.
Every test gives the p that comes out, and `exact` in the result is `FALSE`. One case is different: if
up to 2000 values of `KolmogorovSmirnov` all lie at one end of the range of the distribution or beyond it, there is no chance at all, p is 0 and
`exact` is `TRUE`. A distance that only rounds to 1 is none of these: p is made from what is left to 1.

### divisors-tried-for-an-equation

3, for time. `Optimum` looks for a divisor that shows that an equation has no whole values, before the first split and after each one. Each try reads
the equation once more. The first divisor is that of the variables without bounds, each further one takes in the largest factor left, and one more
try, not counted here, takes in all. Nothing is decided wrongly by it: what is not seen here is left to the splits. No caller can change it, and none
sees it but by more splits.

# Numbers chosen for speed or memory

## least-raise-of-the-conflicts
- Value: 100
- Why: `Cases.Step` allows twice as many conflicts for the last question, and twice 0 is 0. So it adds at least this number. It was not measured: it is small, and gets to a million in 15 turns.
- At the limit: nothing. Above 100 conflicts it is always twice as many.

## blocks-of-a-graph
- Value: 4096, 64
- Why: a choice for speed. Up to 4,096 vertices the rows are in 64 blocks, and a change writes one of them again, 32 KB at most. Above it
  the last changes are kept apart, so a change writes less, and `HasEdge` has more to look at.
- At the limit: nothing happens.

## words-of-a-near-set
- Value: 512
- Why: a choice for speed. Up to member 32,767 a set is one row of words, and a change copies it, 4 KB at most. Above that a change is quicker
  if the last changes are kept apart, and a question is slower.
- At the limit: nothing happens.

## sizes-of-working-arrays
- Value: 15, 16, 64, 127, 128, 512, 1023, 1024, 2048, 4096, 8191, 8192, 16384, 32768, 65536, 131071, 131072, 262144, 524288, 1048575, 1048576,
  2097152, 4194304, 8388607, 8388608, 16777216, 33554432, 67108863, 67108864, 134217728, 268435456, 536870911, 536870912, 1073741824, 2147483648,
  4294967296, 8589934592, 17179869184, 34359738368, 68719476736, 137438953472
- Why: the language has no array whose size is known only while the program runs. So there is a type for each of a row of sizes, and a caller gets the least
  one that is enough. In `Internal/Arrays` each is twice the one before, from 512 words, numbers or 4,096 bytes on. In `Internal/Room`, `Internal/Pieces`
  and `Internal/Words` the steps are 2 to 16 times. The rows go on to more memory than a computer has. A number that is one less is the last place in such an
  array. Memory that is never written costs nothing on macOS and Linux, so an array that is too large takes no more than the pages in use.
- At the limit: the next size is taken. Beyond the last one, `Internal/Room` stops at `largest-table`, and `Internal/Arrays` answers as for a computer without
  memory.

## asking-for-memory
- Value: 1048576, 8388608, 67108864, 536870912, 4294967296, 34359738368, 274877906944
- Why: `Internal/Grid` asks the system for the memory of a large table before the work begins, and gives it back at once. It asks for parts of 8 MB to 256 GB, each
  eight times the one before, as many as add up to the table but for 8 MB. The largest is that of `largest-table`. For up to 1,048,576 elements, which are
  8 MB, the system is not asked.
- At the limit: a table that does not fit gives `NoMemory` before anything has been done. If less than 8 MB are missing, it is seen only when they are taken, and
  the program stops.

## pages-of-a-table
- Value: 2, 6, 7, 8, 16, 32, 64, 128, 257, 512, 1024, 4096, 8192
- Why: a table that grows is made of pages of one size, with a list of the pages, and sometimes a list of such lists. The sizes multiplied reach the limit that is
  named for the table, or go beyond it: 4,096 * 64 and 512 * 512 for `factors-of-a-polynomial`, 64 * 128 * 128 for `splits-above-each-other`,
  1,024 * 1,024 for `polynomials-of-a-basis`, 128 * 1,024 * 16 for `degree-by-a-prime`, 128 * 128 * 128 for the rows of `Optimum`, 4,096 * 8,192 * 64 for `numbers-in-a-table-of-the-solver`,
  64 * 8^6 for `names-in-a-formula`, and 16 * 257 for the 4,096 variables of a program with a cell more. The lists of `Internal/Layers`, eight times as
  large each, the pages of `Internal/Grid` and the frames that hang on each other in `Algebra` and `Expression` have no end but the memory. A hash table is at
  most half full, which is the 2. A matrix is kept in at most 64 pieces, so that a change of one element writes one of them and not all.
  How a limit is divided into pages and lists was measured for the tables of the solver only, see `Internal/Vector`. It changes the time and what a short table takes, and no result.
- At the limit: another page. What happens when all are full stands in the entry of the table.

## blocks-of-text-and-bytes
- Value: 16, 48, 65, 128, 256, 512, 4096
- Why: a `STRING` or `BYTES` cannot be changed in place, and adding to one can copy all of it. So single characters and bytes go into an array first, and the array is
  added when it is full. 65 are 64 characters and the 0X that ends them. In `List` 16 numbers make the 128 bytes. `Expression` has texts of at least 256
  characters that double: 48 of them are 256 * 2^47 characters, more than any memory. Which size is quickest was not measured.
- At the limit: the array is added to the text, and filled again.

## cost-of-a-long-product
- Value: 8600, 17200
- Why: up to 288 limbs, which are 8,600 bits, the time of a product grows with the square of the length. Above it numbers are split, and it is
  three times as long for twice the length. The second number is twice the first.
- At the limit: nothing but the number of steps that a product counts, and so where a limit of steps ends a call.

## two-ways-to-the-same-result
- Value: 2, 4, 5, 8, 16, 16.0, 32, 100, 128, 500, 512, 1000, 1024, 1.0E+9
- Why: for each of these there are two ways that both give an answer as good as the call promises. The number says which one is taken, or how much is done at once,
  and it can only cost time. `FFT` adds up a convolution with fewer than 32 elements in one operand directly. `Integers` divides by all numbers below 100 before it
  looks for factors, takes 128 steps for one common divisor, and asks `IsPrime` where a sieve would need more than 512 divisors for each place.
  `Residues` tries up to 1,000 powers one by one, and has 32 kinds of steps in a longer search. `Distributions` halves 16 trials or more and does fewer one by one,
  and takes an event time for a mean above 16. `Interpolation.AtAll` unpacks a curve unless it has 8 times as many points as are asked for.
  `Spectrum.Symmetric` turns matrices below 16 rows without the detour by three diagonals. `Formula` writes out all pairs of up to 5 literals, 10 clauses,
  and parities of up to 4, 8 clauses. `Differential` looks ahead after 500 steps. `Signal.Resample` keeps a table of weights for whole rates up to 1.0E+9
  if it takes no more than an eighth of the largest table. `Sparse` orders by the pattern alone if half of the elements have a mirror image.
  `Internal/Layers` puts all changes together if that writes at most 4 words for each, `Internal/Dense` looks at 4 degrees at once, and
  `Internal/Transform` has 1,024 roots in the finer of two tables. For most of them no measurement is on record.
- At the limit: the other way. In `Distributions` a sample can be another number from the same distribution.

## tries-that-only-cost-time
- Value: 3, 4, 5, 6, 12, 1000
- Why: each of these looks for a short way, by a prime or a number chosen at hand, and the long way gives the same answer. `Single` tries 3 primes to show that a polynomial has no square as a factor, `Terms` 12 to show that two have nothing
  in common, and 5 numbers to guess a common divisor, which is then tested by division. `Splitting` takes the best of 6 primes and of 4 images: more factors than there are only mean more to put together.
  So does `Single` with 6. `Tree` takes a root out of a number for its prime divisors below 1000, and leaves the rest under the root.
- At the limit: the long way, or a root that could be written shorter. The value is the same.

# Numbers that follow from something else

These are fixed by the format of a number, by a formula or by a method. To change one means to change what it follows from.

## form-of-a-real
- Value: 4.9E-324, 2.2250738585072014E-308, 4.450147717014403E-308, 1.1102230246251565E-16, 52, 1023, 1074, 4503599627370496.0, 9007199254740992,
  1.8014398509481984E+16, 1.0E308, 1.79E308, 1.7976931348623157E+308
- Why: a `REAL` has 53 binary digits and exponents from -1022 to 1023 (IEEE 754). So the least one is 2^-1074, the least one with all digits 2^-1022, and half of
  2^-1021 is still one of those. The largest is 2^1024 less one digit; 1.79E308 is a little below it, and 10 times 1.0E308 is an infinity. Rounding is off by at most 2^-53
  of the value. From 2^52 on every `REAL` is a whole number, from 2^53 on not every whole number is a `REAL`, and from 2^54 on each is a multiple of 4, which makes
  whole turns of a half times pi each.
- At the limit: the value is rounded, is an infinity or is 0, as IEEE 754 says.

## whole-numbers-in-64-bits
- Value: 5, 7, 8, 12, 18, 20, 24, 40, 60, 63, 64, 128, 256, 512, 2147483647, 1073741824, 1000000000.0, 1152921504606846976, 4611686018427387904,
  9223372036854775807, 9223372036854775808.0, 9.0E+18
- Why: an `INTEGER` and a `SET` have 64 bits, numbered 0 to 63, in 8 bytes, 0 to 7. A word of 8 sets has 512 members, an element of a sparse matrix has three words, 24 bytes, a byte has 256 values, and a
  number that is written in 7 bits for each byte goes on while it is 128 or more. An `INT32` ends at 2,147,483,647. Each of 5 steps doubles the bits of an inverse,
  from 3 to 96. An `INTEGER` has at most 19 digits, so 20 places are enough and 18 digits always fit. No number of a variable has more than 12 digits in
  DIMACS. Where numbers are added or multiplied before anything is checked they are kept smaller: 2^60, 2^30 for products, 2^62, 60 and 40 bits, and 9.0E+18 for
  counts that are added as `REAL`s. An exponent up to 1000000000.0 is made an `INTEGER`; a larger one is above every limit of what follows.
- At the limit: a longer number goes the way of `BigNum`, or the call answers `TooLarge` or `Syntax`.

## limbs-of-a-long-number
- Value: 5, 8, 26, 1026, 1900, 2048, 67108863, 1099511627776
- Why: `Internal/Single` and `Internal/Dense` keep numbers below 2^26 in an `INTEGER`. A product of two is below 2^52, so 2,048 of them can be added before
  63 bits are full; `Internal/Single` stops at 1,900 to have room for what is carried. The largest prime for this is below 2^26. The inverse of a limb takes 5
  steps, from 1 bit to 32. A product has twice as many coefficients or limbs as each of its two parts: 2 * 1,024, and 2 * 512 with 2 for what is carried. 512
  limbs go into 2,048 bytes, 8 bits each. 2^40 stands for the modulus where only the size of a number counts: a sum of 1,024 parts is below 2^50, which a `REAL` holds exactly.
- At the limit: the sums are tidied, and nothing is lost.

## limbs-of-an-exact-sum
- Value: 136, 100000000
- Why: the product of the two least `REAL`s is 2^-2148, and that of the two largest is below 2^2048. 136 limbs of 32 bits go from 2^-2176 to 2^2176. So
  there are 128 bits left above the largest product. One addition adds less than 2^32 to a limb, so 100,000,000 of them stay below 2^59, and an
  `INTEGER` holds 2^63.
- At the limit: after so many additions the limbs are tidied, which changes no sum.

## parts-too-small-to-count
- Value: 1.0E-200, 1.0E-100, 1.0E-60, 1.0E-36, 1.0E-34, 1.0E-33, 1.9721522630525295E-31, 1.0E-30, 1.0E-29, 1.0E-28, 1.0E-22, 1.0E-20, 5.0E-20, 1.0E-17,
  1.0E-10, 0.5, 14.0, 20, 60, 80.0, 100, 100.0, 130, 200, 300, 1000, 1000.0, 1.0E+6, 1.0E+20, 1.0E+30, 1.0E+40, 1.0E+50, 1.0E+60, 1.0E+100, 1.0E+200
- Why: a `REAL` has 16 to 17 digits, and the numbers of `Internal/Wide`, which most functions use on the way, have 32. A part that is smaller than that beside the
  rest changes no digit. So a series ends when its terms are below 1e-33 or so of the sum, an iteration when its steps are below 1e-28, and a function
  is its first term for an argument that is small or large enough: for 1.0E-10 the next term of cosh and tanh is 1e-20 of the first.
  Whole numbers here are powers of two, 2^-100 to 2^-300, or exponents of e: e^-80 is 2e-35. For exp(-x^2 / 2) a thousand deviations are far below any `REAL`, as is
  exp(-1.0E+6). The search for an inverse ends when its next step, which goes with the square of the last one, would change nothing.
- At the limit: the result has the same digits with and without the part.

## staying-inside-the-reals
- Value: 1.0E-300, 1.0E-270, 1.0E-200, 3.4395525670743494E-136, 1.0E-60, 0.5, 0.999, 200, 900, 960, 1000.0, 1010, 1020, 1.0E+20, 1.0E+60,
  2.037035976334486E+90, 1.0E+100, 1.0E+150, 1.0E+200, 8.452712498170644E+270, 1.0E+280, 1.0E+290, 1.0E+300
- Why: a product or a sum on the way can be above 1.8e308 or lose digits below 2.2e-308 although the result does neither. From these sizes on numbers are first
  multiplied by a power of two, which changes no digit, or by their largest one, and the result is put back. The square of 1.0E+150 is still a `REAL`, as is the product of 1.0E+280 and a count up to 2^53.
  Each number only has to lie between the sizes that occur and the ends of the range, and not at a certain place. Whole numbers are powers of two.
  Where the logarithm of a result is above 1.0E+20 only its sign counts. 0.999 of the largest `REAL` stands for it where a bound has been rounded.
- At the limit: the numbers are scaled. `Polynomial.Roots` answers `TooLarge` where a root would be above 2^1000 or below 2^-1000.

## results-outside-the-reals
- Value: 1.0E-4, 6.0, 30.0, 180.0, 200, 200.0, 800.0, 1100.0, 5000, 1.0E+13, 1.0E+15, 1.0E+60
- Why: from here on the result is above the largest `REAL`, below the least one, or the same as at the end. Gamma(x) is above 1.8e308 from 171.63 on, and below 1e-361
  from -200 down. Zeta below -1.0E+13 is as large as the Gamma function in it. Erfc(6) is 2e-17, so that Erf is 1. e^800 is 3e347. A logarithm of a normal law beyond 1.0E+60 gives e^(1.0E+60) or its inverse. ErfcScaled(-30) is 2 e^900. Zeta(1100) is 1 and 2^-1100. A Weibull distribution with a shape below 1.0E-4 has a mean of
  10000! or more times its scale. A power of two beyond 5000 leaves the range whatever it is multiplied with, and 1.0E+15 is far outside as an exponent of e.
- At the limit: the call answers an infinity, 0 or 1 at once.

## changes-of-formula
- Value: 0.0001, 0.03, 0.04, 0.12, 0.25, 0.5, 1.41, 1.5, 2, 2.0, 2.5, 3.0, 4.0, 24.0, 40.0, 90.0, 1024.0, 2000.0, 1.0E+15, 1.0E+18
- Why: one formula is good near 0 and another far away, and they change where both have the digits. From 24.0 on the first 17 terms of the series of Stirling leave 5e-39.
  From 40.0 on that of Hankel for Bessel functions, and from 90.0 on that of the exponential integral, have 34 digits; such a series is left when its
  terms grow. Within 0.12 of the zero of digamma 30 terms leave (0.12 / 1.46)^30, 1e-32. Within 0.03 of the zero of the exponential integral 32 terms leave 1e-35.
  From 0.5 to 1.5 ln Gamma is taken beside 1, where it is 0, so that its digits are kept, and up to 2.5 beside 2. Below 0.0001 the series of Carlson have 32 digits.
  Gamma and beta functions are integrated for parameters above 2000.0, and their inverses are expanded from 1.0E+18 on, where that is right to 1e-30.
  A Poisson distribution with a mean of 1.0E+15 is normal to 1e-8 of a deviation. A power up to 1024.0 of a complex number is multiplied out: that takes ten squarings at
  most, and the error is a thousand times that of 32 digits. Below 0.04 the first term of the limit of Kolmogorov is exp(-771), which is 0. The others, such as 1.41, 2 and 3.0,
  choose the side of a formula that loses fewer digits, or a better start for the method of Newton.
- At the limit: the other formula.

## terms-of-a-method
- Value: 2, 4, 5, 6, 7, 9.0, 10, 11, 12, 15, 16, 17, 19, 24, 30, 32, 36, 48, 56
- Why: so many terms, places or stages the method has, and with fewer the digits would not be reached. `Internal/Kernel`: 17 numbers of Bernoulli, 56 terms of ln Gamma beside 2, which
  fall as 4^-k, 30 of digamma, and the rule of Gauss with 20 places, 0 to 19 in 10 pairs. `Internal/Wide`: 36 inverse factorials, of which 26 are used for exp up to
  0.36 (0.36^26 / 27! is 3e-40) and 32 for a sine, and 48 pieces of 2 / pi with 30 bits each, of which the largest `REAL` needs 42, 12 at a time. `Internal/Integrals`: 30 terms and 16 corrections for zeta, which leave
  4e-38, and 32 beside a zero. `Spectrum.Exponential`: 24 terms in groups of 5 (0.25^25 / 25! is 6e-41). `Expression`: 11 terms of sinh below 1. `Differential`: the 7 stages of Dormand and
  Prince, 0 to 6. `Quadrature`: the rule of Kronrod with 21 places, 0 to 10 on each side, and 5 panels to begin with, 0 to 4 between 6 ends. `Elliptic`: at most 15
  steps of Gauss. Each squares what is left, and 1e-34 ends them long before. `Tests`: terms up to 9.0 of the limit of Kolmogorov, where the next is below 1e-60. `Signal`:
  25 terms of a series for exponents below 0.3, down to 2.
- At the limit: this is the whole method, and what it leaves out is below the digits it promises.

## counts-of-the-method
- Value: 0.5, 2, 3, 4, 5, 6, 10
- Why: these count things of which there are so many. A complex number with its tails is 4 lines, 0 to 3, with the real part at 0 and the imaginary part at 2. The last place in a row of n is n - 1, and the last with a
  neighbour n - 2. A clause of two literals adds 3 numbers to a formula. In `Breaking` a clause has 2 numbers before its literals, an inner node of a certificate 2 numbers of its own, and a name in `Formula` 5. A spectrum of real numbers is half as long as the signal.
  A cubic has 4 coefficients, 0 to 3, a section of a filter 6. A matrix is read in 2 passes, one to count and one to store. A sum of three exact products has 6 parts. A decimal digit is below 10. A formula binds at 3
  levels: sums, products and powers. Factors are tested at 3 places, 0, 1 and -1. A remainder is taken as negative when it is above half of the modulus.
- At the limit: this is not a limit.

## degree-of-the-fast-way
- Value: 1024
- Why: nobody chose it. Polynomials by a prime are arrays of this size, 16 KB each for a product, and a table of up to 4 MB for the powers. Kept until somebody needs more: with the usual limit of steps the call ends before that.
- At the limit: a slower way with the same answer.

## room-for-lifting
- Value: 512, 65536, 1048576, 8388608
- Why: nobody chose them. `Single` works with numbers of up to 512 limbs, 13,312 bits, and takes the smallest of three memories, with room for 65,536, 1,048,576 or 8,388,608 numbers of 4 bytes: 256 KiB on the stack, or 4 MiB or 32 MiB from the system. With many factors the memory ends before the 512 limbs: at a degree of 1,000 with 500 factors by the prime it holds some 200 limbs. Kept until somebody needs more.
- At the limit: a slower way with the same answer.

## numbers-of-a-section
- Value: 10
- Why: `Signal` keeps a section of a filter as 10 `REAL`s: its 5 coefficients with 32 digits. A band filter has as many sections as its order says. So a tenth of the largest table is what fits.
- At the limit: `TooLarge`.

## slope-from-five-values
- Value: 2, 2.0, 4, 5
- Why: `Minimum` takes a slope from the values at five places, x - 2 h to x + 2 h. That is exact for polynomials up to the power 4. Beside a bound the places are x to x + 4 h,
  or x - 4 h to x.
- At the limit: where neither fits between the bounds, a smaller h is tried.

## facts-of-mathematics
- Value: 0.36787944117144233, 1.5, 2, 2.718281828459045, 3.0, 3.141592653589793, 4, 6, 12
- Why: pi, e and 1 / e. The least prime is 2, and a number has no divisor above its root but one. i^n changes its sign with n MOD 4 from 2 on. A polynomial without
  a factor of a degree up to half of its own has none. There are primitive roots for 1, 2, 4, the powers of odd primes and twice those. The squares by a prime are those of the
  numbers up to its half. The sine grows from -pi / 2 to pi / 2, with 1.5 inside, and has one sign from 0 to pi, with 3.0 inside. Sines and tangents of the multiples of pi / 12 are known as
  roots, up to a quarter turn, 6, and for the tangent up to 4.
- At the limit: this is not a limit.

## where-a-result-exists
- Value: 0.5, 2, 2.0, 4.0
- Why: F with b degrees below has a mean for b above 2 and a variance for b above 4, and Student has a variance above 2. Erfc lies between 0 and 2. The integral of 1 / t^n from 1 on is
  finite for n above 1. Samples show no frequency above half of their rate.
- At the limit: an infinity or a NaN as the text of the call says, or `InvalidRange` for a filter.

## fewest-values
- Value: 2
- Why: a spread, a slope, a curve, a spectrum and a table for a test need 2 values, points, rows or columns at least, and the error of a line needs 3 points: with 2 the line goes through both.
- At the limit: `TooFew`, or a NaN for the error of a line.

## form-of-graph6
- Value: 2, 6, 63, 258048
- Why: the format of graph6 by McKay. A character stands for 6 bits, plus 63. Up to 62 vertices take one, up to 258,047 take `~` and three more, and beyond that `~~` and six more.
- At the limit: the next form. A longer form than needed is `Syntax`.

## codes-of-a-status
- Value: 9, 60, 61, 62, 63
- Why: these are names for a reason or a kind, which end in "Limit" or stand beside a comparison. The kinds of distributions from 9 on have whole numbers as values.
- At the limit: this is not a limit.

## marks-that-no-value-reaches
- Value: 300.0, 4096, 1000000, 1.0E+9
- Why: each stands for "nothing found" or "zero" among exponents, and is outside of all that can make a difference. The exponent of a `REAL` is from -1074 to 1024, and the sum of two is below 4096. 1000000, as a
  power of two, stands for 0. A chance can have a lower one, for e^-900000 is 2^-1298426, but everything below 2^-1075 is 0 as a `REAL`, and so is the mark. In `Tests` 300.0 only guards a loop: the logarithm of the odds ratio wanted is within 80.
- At the limit: the result is the same as with the exact value.

## whole-determinants
- Value: 104, 1.0E+18
- Why: a determinant of whole numbers is whole. `Linear` computes it with twice 53 bits, 106. If its size and what rounding adds stay below 104 bits, the error is below a half and the nearest
  whole number is the answer. Elements up to 1.0E+18 can be looked at as an `INTEGER`, which ends at 9.2e18.
- At the limit: the determinant is given as it was computed.

## rounding-of-a-few-steps
- Value: 4.440892098500626E-16, 8.9E-16, 2.0
- Why: one operation rounds by up to 2^-53 of the value. 2^-51 is that for four, 8.9E-16 is twice as much again, and 2.0 times 2^-53 is the last digit.
- At the limit: a difference below it can be rounding alone, so it is looked at more closely, or counts as 0.

## places-where-a-filter-is-checked
- Value: 4, 32
- Why: a finished design is compared with its formula at 0 and at 130 places on both sides of each edge, 2^(j / 4) and 2^(j / 4 / order) for j from -32 to 32. The second are so close that the gain of a Butterworth filter falls by
  1.5 dB between two. That of a Chebyshev filter with 1 dB of ripple falls by up to 4.6 dB for order 8 and 10 dB for order 20. The taps of `FirLow` are checked at 8 frequencies for each place of a transform. They are real, so 5 transforms, 0 to 4, tell all 8.
- At the limit: the promise is 1.0E-15 at the places. Between them a filter can be off by more, and pass. Measured with some thousands of places more for each edge: nothing for edges from 2e-5 of the rate on. At the
  narrowest edges that are accepted up to 2.6e-15 for Butterworth and for ripple up to 3 dB, 6.1e-15 for 20 dB, and 2.8e-12 for 60 dB, where the peaks are so narrow that all places miss them. That is still 230 dB below the full gain.
  More places in even steps would cost time and miss such peaks too. TODO.md says which places would not.

## reach-of-a-resampler
- Value: 84
- Why: the rule of Kaiser needs (122 - 8) / (14.36 w) taps for 122 dB and an edge of the width w, as a part of the rate. The edge of `Resample` has its middle at 80 / 84 of half the rate and ends there, so
  w is 4 / 84 and the rule asks for 167. It has 84 on each side.
- At the limit: samples further away do not count.

## parts-of-a-recording
- Value: 9
- Why: `Signal.Power` cuts a recording into parts that overlap by half. With a length of 2 / 9 of it there are at least 8. The values of noise scatter by about a third with 8 parts and by a quarter with 16. This is a
  compromise between that and a step that is 4.5 to 9 times as wide as with one part.
- At the limit: `TooFew` below 9 samples. `PowerInParts` takes another length.

## turns-before-a-range-is-halved
- Value: 3
- Why: `Zeros` can creep towards a zero from one side. If the range is not half as long after 3 turns, the fourth cuts it in the middle, by numbers and by places among the `REAL`s in turn. So at least every
  eighth turn halves the number of `REAL`s in it, which is below 2^64 to begin with, and a search ends after 512 turns at most.
- At the limit: the range is cut in the middle.

## narrowest-panel
- Value: 1.0E-14
- Why: `Quadrature` does not halve a panel that is shorter than 1.0E-14 of its distance from 0. It has some 45 to 90 `REAL`s in it, and the rule asks at 21 places.
- At the limit: the panel stays as it is, and its error is counted.

## calls-of-a-first-look
- Value: 638
- Why: the first look of `Quadrature` takes 5 panels with 21 places each, 4 places between them, and 5 panels cut in half: 105 + 4 + 210, which is 319. Beside an infinity each can be asked twice.
- At the limit: with fewer calls allowed `Integrate` answers `Unfinished` without a value.

## learned-clauses-that-stay
- Value: 2, 255
- Why: `SAT` sorts learned clauses by the number of decision levels in them. Those with at most 2 are never forgotten, after Audemard and Simon (2009), who found these the most useful. Above 255 a
  clause counts as one with 255.
- At the limit: only the order in which clauses are forgotten, and so the time.

## tables-of-the-exact-tests
- Value: 40, 340, 1000, 400000
- Why: these are the sizes that `exact-tests` can need. The paths of `KolmogorovSmirnovTwo` go along the shorter sample, which has at most 1,000 values if the product is up to 1,000,000. The counts of `MannWhitney` for 50 of 100 values
  with ties take 51 * 7,551 places, 385,101. For `KolmogorovSmirnov` a vector goes through up to 2,000 steps only while n d^2 is at most 13. So n d is at most 161.3, and the vector has at most
  2 * 162 - 1 elements, 323. Its table of 1 / k! ends at 40, where that is 1e-48.
- At the limit: it is never reached. An assertion guards the counts.
