# What remains

## Functions, statistics and whole numbers

Stopgaps, limits that a user can meet and that should go:

- `Distributions.MaxPopulation`, 1e9, also the largest total of `Tests.Fisher`: the tails of
  `Hypergeometric` are sums that grow with the square root of the population, and the search
  for the mode multiplies two counts in an INTEGER. Missing: a continued fraction for the tail
  and a product of 128 bits.
- `Bessel.MaxOrder`, 1e6: the time grows with the order. Missing: an expansion for large orders.
- `Residues.MaxPrimeFactor`, 1e15: the time grows with the square root of a prime factor.
  Missing: the index calculus.

Speed:

- Incomplete gamma and beta functions with parameters above 2000 take much longer than others, and their
  inverses longer still.

## Matrices, functions and curves

- Speed: `Minimum` asks for the function often, because every step takes all second derivatives from differences. About 1000 calls for a saddle in 2 variables, and up to 7191 for 6 smooth variables. Update the derivatives from step to step, and take fresh ones only at the end, for the statement about the minimum.
- `Minimum` often stops at a kink away from the minimum, and says `Stuck`. A method without slopes would help there.
- `Sparse`: eigenvalues of sparse matrices that are not symmetric are not there yet. `Lowest`, `Highest` and `Near` answer `NotSymmetric`.
- `Sparse`: the error estimate of `Solve` is made from the last residual. It is often 10 to 100 times larger than the true error.
- `Sparse`: the order of the unknowns looks at one after the other. Joining those that are alike would make it faster.
- `Sparse`: `Iterate` needs many steps, or gives up, for matrices that are not symmetric and have little or nothing on the diagonal. Rows put in a better order first would help. `Solve` has no trouble with them.
- `Quadrature`: a narrow peak far from 0 uses all calls before it answers `Unfinished`, although the error stands still. `NotSettled`, as soon as the rounding of the places alone is above the tolerance and no longer falls, would save that.
- `Quadrature`: where a function is largest at a finite end far from 0 and falls within 1e-4 to 1e-8 of that end's size, the estimate can be up to 3.7 times too low, near 1e-10 of the integral. The rounding of the places beside such an end is counted too low.
- `Signal`: a finished filter is compared with its formula at 131 places for each edge, and narrow peaks of a filter with large ripple lie between them. Places on both sides of each peak, at x = cos((2k + 1) pi / (2 order)) times the edge, would meet them.
- An example that asks `q.size = 0.0` after `Integrate`, to notice that every value was 0.
- `NoMemory` is known only where the system says so, before the work begins, and another program can take the memory in between. macOS promises more memory than there is, so the client `linear-memory` runs on Linux only and nothing tests `NoMemory` on macOS. Some paths are not asked: many elements in `Sparse.Combine`, and the calls without a status. Nothing tests that a long path in `Differential` ends as `NoMemory`.

### Limits that could be better

[LIMITS.md](LIMITS.md) says for each what it costs and what happens there. Nobody chose the first four. They stay until somebody needs more, and more would break no program.

- `Region.MaxSize`, 64: variables of `Minimum` and parameters of `Fitting`. `Differential.MaxSize`, 256 equations.
- `Dense.Size`, 1024, and the numbers and memory of `Single`: what is larger goes a slower way.
- `Quadrature` gives up an integral of 1 / x^p from 0 where p is above 0.956, and it exists below 1.
- `Zeros` takes the zero of a fifth root for a jump, and says `NotSettled` at the right place.
- `Differential`: with half or twice the numbers for the next step the estimated error is too low in some tests. So the estimate depends on them more than it should.
- `Sparse.SolveWith` refuses systems with a condition above 1e14, also where the answer would be right.

## Exact and discrete mathematics

- `Expression`: `Real` and `RealAt` follow a lower and an upper bound of the value, and give away neither. A call that returns both would tell the
  caller how many digits hold: `sin(2) - 2 sin(1) cos(1)` gives 1e-16 for 0, and `Ok`, which says only that there is a value.
Each line is a number, or a method, in the code that stands in for something better. None of them was chosen for its own sake: they came
with the first version of their module. The place in the code has a comment `STOPGAP`.

| What | Where | What a user meets | What would replace it |
|---|---|---|---|
| variables are taken out one after the other | `Terms.GCD` | a common divisor or a factor that has many more than a dozen variables itself can end as `Unfinished` | the sparse interpolation of Zippel |
| the leading coefficient goes into the factors as a power, to make the polynomial monic | `Splitting` | a small product in several variables can take most of a minute to factor if its leading coefficient has variables | the way of Wang, which gives each factor its part of the leading coefficient |
| products and quotients by a prime that take the square of the degree | `Modular` | factoring a polynomial of a degree above some thousands ends as `Unfinished` | products by parts (Karatsuba) or by transforms |
| degree below 1,024 for the fast way | `Dense` | factors and common divisors of a higher degree take many times longer | arrays in blocks, and the same faster products |
| numbers of 13,000 bits, and three sizes of memory, in lifting | `Single` | coefficients with thousands of digits take the slow way | memory of the size that is needed |
| 16,777,215 names of variables | `Formula` | a trap; variables without names go up to 1,073,741,822 | hash tables that count from the first name in each, with fewer bits of the hash in the large ones |
| 134,217,728 numbers in each table of the checker, and the place of deleted clauses is not used again | `Proof`, `Cases` | `Unfinished` for a very long proof, and `TooLarge` for any proof of a formula with more than 67,108,863 variables or 134,217,727 literals, where a clause counts as five more | a table of tables, and moving the clauses together when half of them are deleted |
| 20,000,000 lines of a proof | `Breaking` | `TooLarge` | a proof that is given out in parts, instead of one `STRING` |
| a list or a `STRING` cannot say that there is no memory | `List`, the certificates of `Optimum`, the proofs of `SAT`, `Breaking` and `Cases` | a trap, where the tables of the same call answer `NoMemory` | after 1.0.0: lists and texts that can refuse to grow |
| 4,096 variables and 65,536 constraints, with a cell for each pair | `Program`, `Optimum` | a trap; from text, `TooLarge`; much memory for constraints with few variables | planned for 1.1: rows that hold only what is not 0 |
| a bit for each pair of vertices, in every search | `Clique` | `TooLarge` above some 50,000 vertices, with the default, also if there are few edges | a search among the neighbours of one vertex after another, in an order where each has few that come later |
| graph6 has a character for each six pairs, joined or not | `Graph6` | no text for a graph with a million vertices | the sparse6 format, which lists the edges |
| the bytes of a `BYTES` are read one by one, slower than from an array | `Words`, `Layers`, `List` | `HasEdge` takes longer with more than 4,096 vertices, and `Contains` in a set with members above 32,767 | a way to read 8 bytes of a `BYTES` at once, which the language or its library would have to offer |
| edges are added one at a time | `Graph` | 200,000 edges are 200,000 calls, and each of them changes the graph | planned for 1.1: a call that takes a list of edges, sorts it, and writes the graph in one go |
| `Differentiate` simplifies each level of a formula again, with a hash and a comparison of all that is below it | `Tree` | the time grows with the third power of the levels | each node keeps its hash and what is known about it, so that a level costs only what is new in it. The parts of a derivative that occur many times would still be written out each time; sharing them is a larger change |
| a quotient is written as a product with a power below 0, so that the terms of a derivative are not put over one line | `Tree` | derivatives keep parts such as `x/x` and `x^2/x^2`, which are 1 except where they have no value; `Cancel` takes them out | planned for 1.1: rules that see such a quotient as one term, and keep where it has no value |
| `Simplify` goes through a formula once, from the inside out | `Tree` | with powers of `e`, simplifying the result again can change its form once more. Both forms have the same value, but they are not the same text | after 1.0.0: rules for `exp` and powers that leave nothing for another round, with a test that `Simplify` of its own result is the same |
| steps take longer when a formula has tens of thousands of parts | `Tree`, and the runtime below it | `Expand` can take long to stop with the limits of `Defaults` | a memory manager in the runtime that gives back small records quickly |

For some numbers nobody wrote down a reason, in the code or in the history. They are defaults that a caller can change: 200,000,000 steps in `Clique` and
`Symmetry`, 10,000,000,000 in `Proof` and `Catalogue`, a million conflicts and 200,000,000 characters of proof in `SAT`. `Cases` keeps the proofs of all cases, and no limit counts them together.

`Formula.MaxLength`, 2^28, is fixed. It guards the memory, 2 GB for the formula alone, and by reading nothing breaks above it. It could go once a list can say that it cannot grow.

Linear programs with thousands of variables would need another way to search: in floating point, which is quick but may be wrong, and then
one calculation in fractions for the last basis alone. `Certificate.Check` stays the judge, so nothing that a user relies on would change.

Whole values: where bounds and a divisor leave an equation some whole values, they could still make the bounds of its variables tighter. That needs
a new kind of row in the certificate. And `Optimum` tries one equation at a time for a common divisor. Several equations together, such as `v + w + x + y = 1` and
`v + w - x - y = 0`, need all of them brought into the form of Hermite. The checker needs nothing new for that: a leaf of the kind `Gap` may
add up as many constraints as it likes.

Factoring in one variable could be quicker. With 20 factors in degree 100, a third of the time goes to the arithmetic by a prime, 15% to the products of
lifted numbers, and a quarter to giving out and taking back memory.
