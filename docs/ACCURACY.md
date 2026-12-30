# Accuracy

One ulp is the distance between neighbouring REALs at the exact value. Correct rounding
means at most 0.5. Each function works with 32 digits and rounds once, so a result is
the nearest REAL unless the exact value lies almost halfway between two, or terms cancel.
The largest errors found at random points, many of them near the places where a function
is hard:

| Function | Arguments | Largest error, ulp | Points |
| --- | --- | --- | --- |
| Expm1 to Hypot, 15 elementary functions | the whole domain | 0.5000 | 75000 |
| Gamma | -185 to 172 | 0.4981 | 500 |
| LogGamma | -30 to 1e305 | 0.4986 | 500 |
| Digamma, Trigamma | -30 to 1e6 | 0.4993 | 1000 |
| Beta | 1e-6 to 1e8 | 0.4985 | 500 |
| LogBeta | 1e-6 to 1e8, one to 1e100 | 0.4994 | 500 |
| Erf, Erfc | the whole domain | 0.4990 | 1000 |
| GammaP, GammaQ | a from 1e-3 to 1e5 | 0.4996 | 1000 |
| GammaP, GammaQ | a from 1e5 to 1e33 | 0.4991 | 1000 |
| BetaP, BetaQ | a and b from 1e-3 to 1000 | 0.4984 | 1000 |
| BetaP, BetaQ | a and b from 1000 to 1e7 | 0.4996 | 1000 |
| BetaP, BetaQ | a and b from 1e7 to 1e30 | 0.5000 | 1000 |
| BetaP, BetaQ | a from 1e-3 to 1000, b from 1000 to 1e100 | 0.4993 | 1000 |
| InverseErf, InverseErfc | the whole domain | 0.4999 | 480 |
| InverseGammaP, InverseGammaQ | a from 1e-3 to 1000 | 0.4987 | 480 |
| InverseGammaP, InverseGammaQ | a from 1000 to 1e12 | 0.4997 | 480 |
| InverseGammaP, InverseGammaQ | a from 1e12 to 1e100 | 0.4928 | 480 |
| InverseBetaP, InverseBetaQ | a and b from 0.01 to 1000 | 0.4987 | 480 |
| InverseBetaP, InverseBetaQ | a and b from 1000 to 1e12 | 0.4986 | 480 |
| InverseBetaP, InverseBetaQ | a from 0.5 to 1000, b from 1000 to 1e40 | 0.4984 | 480 |
| InverseBetaP, InverseBetaQ | a from 0.5 to 1000, b from 1e40 to 1e100 | 0.4995 | 480 |
| Bessel.J | orders to 300, x to 400 | 0.4986 | 500 |
| Bessel.Y | orders to 300, x to 200 | 0.4994 | 500 |
| Bessel.I | orders to 300, x to 712 | 0.4971 | 500 |
| Bessel.K | orders to 300, x to 200 | 0.4997 | 500 |
| Density, Lower, Upper | all fifteen distributions | 0.5000 | 22500 |
| InverseLower, InverseUpper | all fifteen distributions | 0.5000 | 12000 |
| Mean, Variance | all fifteen distributions | 0.5000 | 15000 |

The table was measured whole at commit 817cdaf, on Linux. Since then the 32-digit square root below 1e-250
was repaired, which none of the values in the tests reaches, and the sine below 0.5, which these
functions do not call there. The shapes of the distributions went to 500, for beta and F to 300,
the degrees of Student to 1000, the trials of the binomial to 400, the mean of Poisson to 300, the successes of the negative
binomial to 60 and the population to 900.

A tenth of the points was measured again at commit 6f9e804, on macOS arm64, with other points: `measure accuracy ROW COUNT 1` for
every row. The largest error was 0.5000 ulp again. Only Bessel.I was above its row of the table, with 0.4984.
At the same commit these were compared with a third calculation, written for it in another language, which takes
integrals by the trapezoid rule, Taylor steps, power series and full sums:

| Function | Arguments | Largest error, ulp | Values |
| --- | --- | --- | --- |
| F, IncompleteE, IncompletePi | phi to 22, m from -100 to nearly 1, n from -1000 to 1.1 | 0.4861 | 50 |
| CarlsonF, CarlsonC, CarlsonD, CarlsonJ | 0, and 1e-20 to 1e20 | 0.4979 | 64 |
| Jacobi | u from -8 to 15, m from -32 to nearly 1 | 0.4916 | 72 |
| Bessel functions | orders 25 to 2000 | 0.4925 | 94 |
| Skewness and kurtosis of `Running` | 5 to 1000 values from 1e-160 to 1e157 | 0.4830 | 28 |
| Lower, Upper, Density of eight distributions | parameters to 1e9 | 0.4978 | 207 |
| Lower, Upper, Density of nine distributions | chances from 1e-178 to 4e-322 | 0.4740 | 45 |

The transforms of `FFT` for 100, 101, 128, 255, 1000, 1024 and 2187 elements differed from the sum of the definition by at most 9.7e-17
of the largest element.

`measure accuracy 11 500 0` prints the line for a and b from 1e7 to 1e30, and
the last number selects other points. The program is in `tests/tools/measure`. It compares the library
with `tests/tools/reference`, which computes with 80 digits or more by definitions, plain
series, integrals and full counts, and shares no code with the library. Its arithmetic is
compared with `@oberon/bignum`. The 230 constants in `src` come from it too. The rows of the inverses are the worst of four such runs.

**Functions without a row.** The tests of the package hold 11293 exact values from the
same program. They cover the functions above and the exponential, sine, cosine and Fresnel
integrals, Dawson's function, Lambert W, zeta, the elliptic integrals, sums, statistics,
hypothesis tests and filters. Among the points are zeros, poles, the ends of the range, subnormal numbers,
infinities, NaN and both sides of the places where a method changes. The tests allow 0.51 ulp,
except in the cases listed at the end of this section. The twelve functions from `ExpIntegral`
to `ZetaMinusOne` were also compared with a second, independent calculation at 3000 random points.

**Elliptic functions do not keep the 0.51 everywhere.** The integrals in `Numbers.Elliptic` do, at all
points tested. `sn` and `cn` do not beside their zeros: there the absolute error is about 1e-31 times u,
not half a unit in the last digit. The tests allow 30 ulp at the REAL next to a zero. For m = 0
and m = 1 they are sines, cosines and hyperbolic functions and keep the 0.51 there too.

**Inverses far apart.** With parameters from 1e-6 up, small ones to 1e-150 and large ones to 1e300, and
tails down to 1e-300, the neighbours of the result were checked to enclose the chance: 480
inverses, none wrong. In 150 of them the result is an end of the range, where only one side
can be checked. `measure enclose LAW COUNT SEED` repeats it, with 8 inverses for each of the
seeds 1 to 6.

Inverses search between two proven bounds, so they end at the right place. The series,
continued fractions and integrals underneath run until the next term no longer counts. Their
loops have no limit on the steps. That they stop soon was seen in random calls, not proven.

**Whole numbers.** The tests hold 1088 values of `Numbers.Integers` and `NearestFraction`. They
also compare `IsPrime` with the sieve on three stretches of 5000 numbers, and check products,
powers, inverses, factors and binomials by their definitions. `NearestFraction` agrees with a
search of every denominator, up to 255, for 102924 numbers from 5e-324 to 9.2e18 and their
negatives. 3235 of them lie halfway between two fractions.

**Samples.** Twenty sets of 10000 samples each stay as close to `Lower` as chance allows, by
the distance of Kolmogorov.

Where less than 0.51 ulp is promised:

- **Beside a zero** of sn and cn, see above, and of LogGamma, LogBeta, CosIntegral, J or Y, or a negative zero of Digamma, the
  absolute error stays near 1e-31, so the relative error grows. The positive zero of Digamma
  and the zero of ExpIntegral keep the 0.51. At the REAL right next to a zero the largest error found was
  1.5 ulp, 32 ulp for Y at its worst, and 62 ulp for LogBeta, at LogBeta(0.34760948061943053, 15.33956820197834) = 8.7e-18. LogBeta is 0
  where Beta is 1, along a curve through a = b = 1, and was off by less than 2e-31 there.
- **Where terms cancel** in statistics, 30 digits of the largest term are good, and the
  table counts only what exceeds that. Skewness of symmetric data comes out near 1e-32,
  not always as 0. The residual of a
  line is good to 1e-30 of the spread of y. So is its intercept, times 1 + |mean of x| / spread of x:
  for pairs on a line through 0 it comes out that small, not always as 0. With x a million
  spreads away from 0, that was 2e-25 of the spread of y.
- **Hypothesis tests** compute p from the statistic as a REAL. Then p is good
  to 1e-14 of itself, and to what the rounding of the statistic makes of it as well. As a share of p that is up to 1e-16 times
  t squared, or times the larger one of the statistic and the degrees of freedom for a chi squared and a variance, or
  times the larger degrees of freedom for F. The ends of
  an interval are good to 1e-15 of its middle and width, to 1e-14 for the odds ratio.
  The distance of KolmogorovSmirnov is good to 2e-16, and its p to 2.3e-16 of itself for each value. p is not made
  from the rounded distance: what is left to 1 has digits of its own.
  An exact p of both tests of Kolmogorov and Smirnov has its digits also where it is as small as 1e-300: it was
  compared with whole numbers for up to 2000 values, in the middle and far out.
  The approximate p of the tests by ranks is good to 1e-13 of the approximation.
- **Distributions** with parameters beyond those of the table: only the functions underneath
  have been compared there.
