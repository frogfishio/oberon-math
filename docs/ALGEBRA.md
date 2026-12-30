# Exact symbolic algebra

Polynomials, their factors and roots, formulas with functions, and systems of polynomial equations. Fractions have any size and
nothing is rounded, except where a procedure says `Real`. Every type is a plain value: assignment copies, and there is nothing to close.

This program finds where a curve has its extreme points.

```oberon
MODULE Main;
IMPORT Algebra := Numbers.Algebra, Roots := Numbers.Roots, Console := IO.Console, Text;

PROCEDURE main(): INTEGER;
VAR p, d: Algebra.Polynomial; roots: Roots.List; root: Roots.Root; i, at: INTEGER; x: REAL;
BEGIN
  ASSERT(Algebra.Parse("x^4 - 4 x^2 + x", p, at) = Algebra.Ok);
  ASSERT(Algebra.Derivative(p, "x", d) = Algebra.Ok);
  ASSERT(Roots.Isolate(d, roots) = Roots.Ok);
  FOR i := 0 TO Roots.Count(roots) - 1 DO
    Roots.Get(roots, i, root);
    ASSERT(Roots.ToReal(d, root, x) = Roots.Ok);
    ASSERT(Console.PrintLine(Text.FromReal(x)) = 0)
  END
RETURN 0
END main;
END Main.
```

| Module | For |
|---|---|
| `Numbers.Algebra` | polynomials: arithmetic, division, common divisors, resultants, derivatives |
| `Numbers.Factors` | factors that cannot be split, or only those that occur more than once |
| `Numbers.Roots` | all real roots, each between two fractions |
| `Numbers.Expression` | formulas with functions: simplify, expand, differentiate, evaluate |
| `Numbers.Groebner` | systems of polynomial equations |
| `Numbers.Rational` | the fractions, with `ToReal` and `FromReal` |

## Statuses and limits

An operation that computes something returns a status, 0 for `Ok`. Results come last and stay as they were unless the status is `Ok`.
`Describe` of each module turns a status into a sentence.

Procedures whose time can grow without a bound that is easy to see have a twin with `Within` at the end, which takes `Limits`:

```oberon
Algebra.Defaults(limits);              (* 100,000,000 steps and 1,000,000 terms *)
limits.steps := 1000000;               (* 0 allows nothing *)
status := Factors.FactorWithin(p, limits, f);
```

A step is one operation on two small coefficients; long numbers and new terms count for more. The count of steps does not depend on the
machine: the same call always ends in the same way, unless memory runs out. When a limit is reached, the status is `Unfinished` and nothing is given.
A number can have any length. Reading its digits counts as steps, and a limit stops a number that is too long before the work on it begins.
`Rational.Parse` and `Program.Parse` have no limit, so look at `LEN(text)` first if a stranger wrote it.
The power of a variable is at most `Algebra.MaxPower`, 1,000,000,000; above that the status is `TooLarge`.
The limits of `Defaults` are meant for your own computations. Set lower ones for texts from outside, and try on your computer how long they take.
A step of `Expand` or `Simplify` takes longer for formulas with tens of thousands of parts, so it can be long until the 100 million
steps of `Defaults` stop them: the memory manager of Oberon 1.2 is slow when many small records are given back. Where nobody should wait that long, call
`ExpandWithin` or `SimplifyWithin` with fewer steps.
A Groebner basis can have at most `Groebner.MaxElements`, 1,048,576, polynomials while it is found; time ends long before. Formulas have at most `Expression.MaxHeight`, 1,000, operations inside each other; why is in [LIMITS.md](../LIMITS.md). `Differentiate` is quick up to
about 200.

There can be 4,096 variables in one computation, `Algebra.MaxVariables`; with more, the status is `TooLarge`. A term takes memory for the variables that
it has, not for all there are, and each eight variables after the first eight count as a term for the limits. A polynomial can have 262,144
factors, and degrees up to 2,097,151 are worked with by a prime number; after that the status is `Unfinished`. Time ends long before both. Why these
numbers, is in [LIMITS.md](../LIMITS.md).

Sums, products, quotients and Groebner bases may have thousands of variables if each term has few of them. Common divisors and factors are harder:
if a divisor itself has many more than a dozen variables, `GCD`, `Factor` and `Resultant` can end as `Unfinished`.

## Polynomials

`Parse` reads `3 x^2 y - 1/2 (x + y)^3`. A name is a letter, then letters, digits and underscores, so `xy` is one variable and `x y` a product.
Decimals such as `0.25` are fractions. `1e5`, `3e-5` and `3e+5` are refused, as people read a power of 10 there: write `100000`, or `3 * e - 5` with spaces if e is a variable. `Format` writes a text that `Parse` reads back as the same polynomial.

`DivMod` and `ExtendedGCD` need one variable. `ExtendedGCD(a, b, s, t, d)` gives `s a + t b = d`, which proves that `d` is a greatest common divisor
together with the two divisions. `GCD` works for all; it is checked before you get it: it divides both, and what is left was
shown to have no common divisor. With whole coefficients the common number is kept: the divisor of `4 x` and `6 x` is `2 x`.
With any fraction, the result has whole coefficients without a common divisor.

## Factors

`Factor` splits as far as fractions as coefficients allow: `x^2 - 2` stays. `SquareFree` is much quicker, and only separates factors by
how often they occur.

The factors were multiplied and compared with the polynomial before you get them. **That none can be split further is not proved to you**: it rests on
this program. Polynomials that split into very many factors for each prime number can take a time that doubles with each two of them (this is
the method of Zassenhaus, without lattice reduction). They end with `Unfinished`.

In several variables a small product can take long as well, if the coefficient of the highest power has variables itself. The product of
`-2 x^2 y^3 z^3 + 8 x^2 y^3 z - 6 y z^2 - 4 x + 5` and `-4 x^3 y^2 z^2 - 4 x z + 2` ends near the default limits; most of its kind take
far fewer steps. `FactorWithin` sets a limit.

## Roots

`Isolate` gives each real root once, with its multiplicity, between two fractions. A root that is a fraction is given as itself. To check
a result: the polynomial without its repeated factors has different signs at `low` and `high`, and `CountBetween`, which works by another method
(Sturm instead of Descartes), counts the roots in between and altogether.

`Refine(root, p, width)` makes the gap as small as you like. `ToReal` gives the `REAL` that is nearest to the root, with no exception.

## Formulas

Everything is about real numbers. A formula has a value or is undefined, and it is undefined if any part of it is. `a^0` is 1 for every `a`. A power
of a number below 0 needs a whole exponent, so `(-8)^(1/3)` is undefined.

Functions are `sqrt`, `exp`, `log` (also `ln`), `sin`, `cos`, `tan`, `asin`, `acos`, `atan`, `sinh`, `cosh`, `tanh` and `abs`, and constants `pi` and `e`.

`Simplify` keeps the value and where there is one. That is why some things stay that other programs change:

| Formula | `Simplify` | `Cancel` | `where` |
|---|---|---|---|
| `sqrt(x^2)` | `abs(x)` | `abs(x)` | |
| `x/x` | `x/x` | `1` | `1/x` |
| `x^3/x` | `x^3/x` | `x^2` | `1/x` |
| `1/x - 1/x` | `0/x` | `0` | `1/x` |
| `sqrt(x)^2` | `sqrt(x)^2` | `x` | `sqrt(x)^2` |
| `exp(log(x))` | `exp(log(x))` | `x` | `log(x)` |
| `(x^2 + 1)/(x^2 + 1)` | `1` | `1` | |

`where` lists what must have a value so that `Cancel` changed nothing. All rules are at the top of `Numbers.Expression`.

**Two formulas that do not become the same can still be equal.** No program can decide that for all formulas. That two become the same proves that
they are equal; the opposite proves nothing. For formulas that are polynomials, `ToPolynomial` and `Algebra.Equal` do decide it.

`Differentiate` gives the derivative: where the formula has a value around a point, and the result has one there, that is it. The result can lack a value where
there is a derivative, as for `x abs(x)` at 0, and have one where the formula has none: `1/x` for `log(x)` below 0.

`Exact` gives the value as a fraction if the rules show that it is one, and otherwise says `Undefined`, `Unbound` or `Inexact`. `Inexact` is not a
statement about the number: it can still be a fraction, or have no value.

`Real` and `RealAt` say with `Ok` that the formula has a value, and with `Undefined` that it certainly has none. Fractions are worked out exactly and
rounded once. All else is `REAL` arithmetic with the functions of `Math`, and each number is kept between two bounds. If they cannot tell on which side of 0
the `u` in `1/u`, `log(u)` or `sqrt(u)` lies, or whether `tan(u)`, `asin(u)` or `acos(u)` exists, the status is `Inexact`: so for `1/(sin(2) - 2 sin(1) cos(1))`,
which has no value. The bounds hold if the functions of `Math` are off by less than 16 units in the last place; their documentation promises 2. A part can also be
too small for a `REAL`, below 1e-323: its sign is kept, so `sqrt(-exp(-1000) - exp(-1001))` is `Undefined`, but `log(exp(-1000) + exp(-1001))` is `Inexact`, although it has a value.
In 80000 random formulas, compared with 70 digits, no `Ok`, no `Undefined` and no bound was wrong. Of 16660 ordinary ones with a value 2 were `Inexact`, and of 15329
with parts from 1e-400 to 1e312 there were 180.

**How near the number is** they do not say. If numbers almost cancel, few digits may be right, or none: `sin(2) - 2 sin(1) cos(1)` is 0 and gives about 1e-16, with `Ok`.
NaN and infinity are never given: the status is `Undefined`, `Inexact` or `TooLarge` then.

## Systems of equations

`Basis` turns polynomials into a reduced Groebner basis, which has the same common zeros. With `Lexicographic`, the last variable stands alone in
the first polynomial, if there are only finitely many solutions; `Numbers.Roots` finds its values. With `GradedReverse` it is mostly much quicker, and
answers the other questions: `Reduce` gives 0 exactly for the polynomials that follow from the equations, and the basis is `1` if there is no solution, also among complex numbers.

`BasisWithCofactors` also says how the basis comes from the equations, and `Check` goes through that: by multiplying out, and by Buchberger's theorem.
`Check` does not need to know how the basis was found, but shares the arithmetic with it.
To find the cofactors takes longer than to find the basis, sometimes much longer: call `BasisWithin` first if you do not know the equations.

The size of a basis can grow with a double exponent. Set limits when the equations come from outside.

## What can be checked, and what cannot

| Result | How to check it |
|---|---|
| quotient and remainder | multiply back |
| common divisor in one variable | divide both, and `ExtendedGCD` |
| common divisor in several | divide both; that it is the greatest rests on this program |
| factors | `Factors.Product`; that they cannot be split rests on this program |
| roots | signs at both ends, and `CountBetween` |
| derivative of a polynomial | difference quotients |
| basis | `Groebner.Check` |
| simplified formula | by values only |

## What was checked

On macOS arm64, with seeded random cases and planted faults that the tests must catch. Polynomials: against values at points, resultants against determinants worked out from the Sylvester matrix,
and derivatives against difference quotients. Factors: against products of polynomials that cannot be split by Eisenstein's criterion, and against trying all small
divisors. Roots: against polynomials with known roots, and Wilkinson's published ones. Formulas: against values and
derivatives computed side by side with plain `REAL` arithmetic, with the places where there is no value. Bases: against examples from the book of
Cox, Little and O'Shea, the known sizes for the cyclic roots, and random equations with a known solution.
No other algebra program was at hand to compare with.
