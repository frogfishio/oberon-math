# Changelog

## 1.0.0

The first release.

- Provide elementary functions that the standard library lacks, neighbouring REALs and tolerant comparison.
- Provide exact sums, dot products, norms and a fused multiply-add.
- Provide the gamma, error, incomplete gamma and incomplete beta functions, their inverses, and the Bessel functions of whole order.
- Provide the exponential, sine, cosine and Fresnel integrals, the scaled error function, Dawson's function, Lambert W and the zeta function.
- Provide the elliptic integrals of Legendre and Carlson and the elliptic functions of Jacobi.
- Provide filters, resampling, correlation, delays and spectra of recordings in `Numbers.Signal`.
- Provide statistics of arrays, of vectors and columns of a matrix, and of streams that merge: moments, quantiles, line fits and histograms.
- Provide fifteen probability distributions with density, both tails, their inverses, mean, variance and samples from a seed.
- Provide thirteen hypothesis tests, exact for small samples, with confidence intervals, also for vectors and columns of a matrix.
- Provide number theory over the whole range of INTEGER, and the best fraction near a REAL.
- Provide orders, primitive roots, square roots and logarithms modulo a whole number.
- Provide matrices of any size as plain values, linear equations, least squares, eigenvalues, singular values and the matrix exponential.
- Fill or change large matrices in any order, from a function with `Matrix.Fill`, or by element or rows with `Numbers.Draft`.
- Check what `Symmetric`, `SVD` and `General` promise before they answer `Ok`.
- Provide sparse matrices with direct and stepwise solution and chosen eigenvalues.
- Provide Fourier transforms of any length and exact convolution of whole numbers.
- Provide polynomials with proved bounds for their roots, and complex numbers.
- Provide zeros, minima, integrals, curves through points, fits and differential equations, each with an estimate of its error.
- Let the caller limit work that can last long, with `Limits`, `Defaults` and `...Within`. A limit of 0 or less allows nothing.
- Provide graphs, their cliques, canonical forms and automorphisms, and catalogues of graphs.
- Provide a SAT solver with proofs, a checker for them, and hard formulas in cases that can be resumed. `examples/cases` keeps the record of a long
  search in a file.
- Provide exact linear and integer programs with certificates.
- Provide fractions, polynomials in any variables with factors and real roots, formulas that can be simplified and differentiated, and Groebner bases.
