# Exact and discrete mathematics

Bit sets of any size, graphs, exact clique searches, and a SAT solver whose answers you can check. Every type is a plain
value: a new variable is empty, assignment copies, and there is nothing to close. The one exception is `SAT.Solver`.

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
  ASSERT(SAT.Solve(f, answer) = SAT.Unsatisfiable);
  ASSERT(Proof.Check(f, answer.proof, at) = Proof.Ok);
  ASSERT(Console.PrintLine(answer.proof) = 0)
RETURN 0
END main;
END Main.
```

`examples/ramsey/Main.ob` goes on from there: R(3,3) = 6, R(3,4) = 9 and R(4,4) > 17.

| Module | For |
|---|---|
| `Numbers.BitSet` | sets of numbers from 0, without the limit of 63 that `SET` has |
| `Numbers.List` | lists of `INTEGER` that grow |
| `Numbers.Graph` | graphs, undirected or directed, also with millions of vertices |
| `Numbers.Graph6` | the graph6 and digraph6 text formats |
| `Numbers.Clique` | largest cliques and independent sets, counting and listing cliques |
| `Numbers.Symmetry` | canonical forms, isomorphism and automorphisms of graphs |
| `Numbers.Catalogue` | all graphs without a clique and an independent set of given sizes |
| `Numbers.Formula` | building statements for the solver |
| `Numbers.DIMACS` | the DIMACS CNF text format |
| `Numbers.SAT` | the solver |
| `Numbers.Proof` | the proof checker |
| `Numbers.Rational`, `Numbers.Rationals` | fractions without rounding, and lists of them |
| `Numbers.Program` | writing linear programs |
| `Numbers.Optimum` | solving them exactly |
| `Numbers.Certificate` | the checker for their answers |
| `Numbers.Cases` | solving a hard formula in cases, with a record to go on from |
| `Numbers.Breaking` | leaving out searches that differ only in the order of like objects |

## Bit sets and lists

```oberon
BitSet.Include(s, 700); BitSet.IncludeRange(s, 5, 9); BitSet.Exclude(s, 6);
IF BitSet.Contains(s, 700) THEN ... END;
i := BitSet.Next(s, BitSet.None);
WHILE i # BitSet.None DO ...; i := BitSet.Next(s, i) END;
BitSet.Union(a, b, a);                          (* a result may be an operand *)
text := BitSet.Format(s)                        (* "{5, 7..9, 700}" *)
```

Also `Clear`, `Count`, `Last`, `IsEmpty`, `Intersection`, `Difference`, `SymmetricDifference`, `IsSubset`, `IsDisjoint`, `Equal`,
`FromSet` and `FromFlags`. A member can be any
`INTEGER` from 0 up to `MaxMember`, the largest but one. A set takes memory for its members only, up to 24 bytes for
each if they are far apart, and 8 to 10 for 64 of them in a row.

A `List` has `Add`, `Get`, `Count`, `Append`, `Clear`, `Equal`, `StartsWith` and `Format`.

## Graphs

Make one with `Create`, `CreateDirected`, `Complete`, `Circulant` or `Paley`, change it with `AddEdge` and `RemoveEdge`, and ask
with `HasEdge`, `Neighbours`, `Predecessors`, `Degree`, `Order`, `EdgeCount`, `IsClique`, `IsIndependent` and `Equal`. `Complement`,
`Induced` and `Relabel` make new graphs. `Components` numbers the connected parts. A directed graph may have loops.

A graph can have up to `MaxOrder`, 2,147,483,647, vertices. It takes memory for its edges, 35 to 46 bytes for each if they are far
apart, and about three bits for each pair of vertices if there are many. While it changes it can take several times that for a moment. `Complement` and `Complete` give nearly all edges, so they always
take one bit for each ordered pair. If the computer has no more memory while a graph is made or changed, the program stops, as it does for
a `STRING`.

`Colour` colours the vertices so that joined ones differ. The number of colours is an upper bound, and the size of a clique is a
lower one. When the two meet, the bound is exact.

`Graph6.Parse` takes only text that `Graph6.Format` writes, with an optional header. Its statuses are `Ok`, `Syntax`, `TooLarge`,
`Truncated` and `NoMemory`. The format has a character for each six pairs of vertices, joined or not, so it does not suit graphs with
very many vertices and few edges.

## Cliques

```oberon
IF Clique.Maximum(g, best) = Clique.Ok THEN ...    (* proved: none is larger *)
ELSE ...                                           (* Unfinished: best is a clique, perhaps not the largest *)
END;
Clique.StartListing(g, 4, all);
WHILE Clique.Next(all, clique) DO ... END;
ASSERT(Clique.Status(all) = Clique.Ok);            (* these were all *)
```

`MaximumIndependent`, `Count`, and forms ending in `Within` that take `Limits`. The limits are `steps`, passes over one row
of the graph, 200 million by default, and `memory` in bytes, 1 GB by default. Set them with `Defaults(limits)` first and then change what
you need. Directed graphs are not accepted.

A search keeps a bit for each pair of vertices in memory, two to four times over. So with the default it takes graphs with up to some
50,000 vertices, and answers `TooLarge` for more. `NoMemory` means that the computer has not so much. In both cases `best` and `count`
are unchanged. Listing keeps nothing and has no such limit.

## Symmetry

```oberon
status := Symmetry.Isomorphic(g, h, mapping);        (* Ok: vertex v of g is vertex List.Get(mapping, v) of h *)

status := Symmetry.Analyse(g, a);
Graph6.Format(a.form)                                (* the same text for g under any names *)
Symmetry.GroupOrder(a)                               (* the number of automorphisms, such as "4976640000" *)
Symmetry.Generator(a, i, mapping)                    (* i < a.generators: together they give all automorphisms *)
List.Get(a.orbits, v)                                (* the least vertex an automorphism can take v to *)
```

A renaming is a `List` as `Graph.Relabel` takes it. `a.places` is the one that turns `g` into `a.form`. The number of
automorphisms is also the product of `a.factors`.

A graph that is not connected is searched part by part, so many small parts, as in a table of molecules, are no harder than each
of them alone. Equal parts cost no more than others: 200 separate edges take 1,800 steps, and 400 take 3,600.
One large part without much structure is another matter. In a random graph with few edges most of the vertices are in one part, and
`Analyse` takes long for thousands of them.

`AnalyseWithin(g, colours, limits, a)` takes a colour for each vertex, any `INTEGER`, that every renaming must keep. Compare two
coloured graphs with `Match(a, b, mapping)`.

| Status | Meaning |
|---|---|
| `Different` | from `Isomorphic`: no renaming makes the graphs equal |
| `Unfinished` | the limit was reached, 200 million steps by default. Nothing is known. |
| `TooLarge` | it needs more memory than `limits.memory`, 1 GB by default. That is enough for a connected part of about 40,000 vertices. How many vertices all parts have together matters little |
| `NoMemory`, `Internal` | see `Describe` |

Each form, renaming and generator is checked against the graph before you get it, and `IsIsomorphism(g, h, mapping)` checks one
again. That a graph has *no* renaming, or no more automorphisms, rests on the search being right and cannot be checked from the
result.

The form is the same on every machine, but may change with the version of the library. Do not store it as a key for good.

## Catalogues of graphs

```oberon
Catalogue.Start(3, 5, c);                            (* no triangle, and no 5 vertices that are all apart *)
WHILE Catalogue.Count(c) > 0 DO
  Catalogue.Get(c, 0, g); ...                        (* one of the graphs with Order(c) vertices *)
  ASSERT(Catalogue.Extend(c) = Catalogue.Ok)         (* go on to one vertex more *)
END                                                  (* Order(c) is now 14, so R(3,5) = 14 *)
```

Every graph is there once up to isomorphism, in canonical form. A size is 1 or more; `Any` in its place stands for no condition.
`Catalogue.Format(c)` writes graph6, one line for each graph, which other programs can read.

`Ok` also means that the numbers were checked by counting in a second way, which notices a graph that is missing or there twice.
`Unfinished` comes from the limit in `ExtendWithin`, ten thousand million steps by default, and `Internal` means that the check
failed. `TooLarge` comes at `MaxOrder`, 4,096 vertices. The catalogue is unchanged unless the status is `Ok`.

## Formulas

A variable is a number from 1. The number itself says "true" and its negative says "false".

| Call | Meaning |
|---|---|
| `Variable(f, name)` | the variable with this name, made when it is first used |
| `NewVariable(f)` | one more without a name |
| `Require(f, a)`, `Either(f, a, b)`, `Implies(f, a, b)`, `Equivalent(f, a, b)` | as they say |
| `Clause(f, list)`, `NotAll(f, list)` | at least one is true, at least one is false |
| `AtMostOne(f, list)`, `ExactlyOne(f, list)` | |
| `AtMost(f, list, k)`, `AtLeast(f, list, k)`, `Exactly(f, list, k)` | how many are true |
| `Parity(f, list, odd)` | the exclusive or of all of them |

A name may be any text.
The counting calls and `Parity` may add help variables, with the next free numbers: after `AtMostOne` for the variables 1 to 6, the variable 7 can be one of
them. So `Declare(f, count)` all your numbers before the first of these calls, or take each new one from `Variable` or `NewVariable`. A clause of yours with a help
variable stops the program with a line that says so. `IsHelp(f, variable)` tells them apart, `WithoutHelp(f, model, model)` takes them out of a model, and after `Adopt(f)` they are like all others.
`DIMACS.Parse` and `DIMACS.Format` read and write a formula.

A formula has room for `MaxLength` literals and ends of clauses, 268,435,456 or 2 GB, and one more stops the program. `Length(f)` says how many there are. A clause of n
literals adds n + 1. `AtMost(f, list, k)` adds at most 7 k + 2 for each literal in the list, `AtLeast` the same with n - k for k, `Exactly` both, and `Parity` at most 20 for
each literal and one more.
The statuses are `Ok`, `Syntax`, `TooLarge`, `Truncated` and `Corrupt`, when the header does not agree with the clauses.
`DIMACS.Defaults` allows a million variables, ten million clauses and fifty million literals.

## Solving

`SAT.Solve(f, answer)` gives one of three verdicts.

| Verdict | In `answer` |
|---|---|
| `Satisfiable` | `model`: the variables that are true. It was checked against `f` before it was returned. |
| `Unsatisfiable` | `proof`: a DRAT proof as text, for `Proof.Check` or any other checker. `Solve` has not checked it: until you do, the answer rests on the solver |
| `Undecided` | `reason`: `ConflictLimit`, `ProofLimit`, `TooLarge`, `NoMemory` or `Internal`. `SAT.Why` says it in words. A long proof can [run out of memory with a trap](#what-traps) before `NoMemory`: set `limits.proof` to `FALSE` to do without one. |

`SolveWithin` takes `Limits`: `conflicts` (a million by default), `proofLength` in characters (200 million, which are 800 MB in the memory) and `proof`, which is
`FALSE` to do without one. There is no limit in seconds.

To ask many similar questions, keep a `Solver`:

```oberon
verdict := SAT.Continue(solver, f, assumptions, limits, answer);
Formula.Clause(f, more);
verdict := SAT.Continue(solver, f, assumptions, limits, answer);   (* keeps what it learnt *)
SAT.Close(solver)
```

After `Undecided` the same call goes on from there. If `f` is another formula, the solver starts again by itself. When it is
unsatisfiable under assumptions, `answer.core` has some that are enough for that, and the proof is for `f` with each of them
added by `Require`.

## Checking

`Proof.Check(f, proof, errorAt)` shares no code with the solver apart from reading the formula. `Ok` means that `f` has no model.

| Status | Meaning |
|---|---|
| `Syntax` | not DRAT in text form, or a variable more than `Proof.MaxNew`, 16 million, above those of the formula. The binary form is not supported. |
| `NotImplied` | a line that is neither RUP nor RAT on its first literal |
| `Missing` | a deleted clause that is not there |
| `Truncated` | the proof ends before a contradiction |
| `Unfinished` | the proof takes more steps than allowed, ten thousand million by default, or does not fit into the tables of the checker next to the formula. Nothing is known. |
| `TooLarge` | the formula alone does not fit: more than 67,108,863 variables, or more than 134,217,727 literals, where each clause counts as five more. Nothing is known |
| `NoMemory` | there is no memory for the tables. Nothing is known |

`errorAt` is where the line at fault starts. Deletions are carried out exactly as written, also of clauses with one literal,
which `drat-trim` ignores.

To have a result checked without this library, write `DIMACS.Format(f)` and `answer.proof` to files: any checker for DRAT in text form reads them.

## Solving in cases

A hard formula is split into cases that are solved one by one, with a record in a file. This is `examples/cases/src/Search.ob` as it stands, and
[examples/cases/src/Main.ob](../examples/cases/src/Main.ob) uses it for seven pigeons in six holes. Stop it at any time and start it again: `oberon run --release --member examples/cases`. For your own program copy
`Search.ob`.

```oberon
(* A long search that keeps its record in a file, and goes on from it when it is started again. Only one program at a time may use the file. *)
MODULE Search;
IMPORT Formula := Numbers.Formula, Cases := Numbers.Cases, SAT := Numbers.SAT, List := Numbers.List, Files := IO.Files, Bytes, IO;

CONST
  FileFailed* = 100;                                   (* the file could not be read or written *)
  Longest = 2000000000;                                (* bytes in a record *)

PROCEDURE Append(path, text: STRING): BOOLEAN;
VAR file: Files.File; block: ARRAY 4096 OF BYTE; part: Bytes.Range; at, sent: INTEGER; good: BOOLEAN;
BEGIN
  good := Files.OpenAppend(file, path) = IO.Ok; at := 0; part.start := 0;
  WHILE good & (at < LEN(text)) DO
    part.count := 0;
    WHILE (part.count < LEN(block)) & (at < LEN(text)) DO block[part.count] := ORD(text[at]); INC(part.count); INC(at) END;    (* a record is ASCII *)
    good := Files.WriteAllRange(file, block, part, sent) = IO.Ok
  END;
  IF Files.Close(file) # IO.Ok THEN good := FALSE END  (* some failures show only here *)
RETURN good
END Append;

(* The answer of Cases.Step, or of Cases.Resume if that is why it stopped, or FileFailed. *)
PROCEDURE Solve*(f: Formula.Formula; variables: List.List; path: STRING; limits: SAT.Limits; most: INTEGER; VAR run: Cases.Run): INTEGER;
VAR allowed: SAT.Limits; record: STRING; report: Files.Report; status, at: INTEGER;
BEGIN
  allowed := limits; record := ""; Cases.Start(f, variables, run);  (* a case for every way to give the variables a value *)
  IF (Files.ReadText(path, Longest, record, report) # IO.Ok) & (report.reason # Files.Missing) THEN status := FileFailed
  ELSE status := Cases.Resume(run, record, at)         (* checks every proof again. Without a file the text is empty, and that is Truncated *)
  END;
  IF (status = Cases.Ok) OR (status = Cases.Truncated) THEN      (* else the file stays as it is *)
    status := Cases.Ok;
    IF Files.WriteText(path, Cases.Record(run), report) # IO.Ok THEN status := FileFailed END      (* only what is complete, in one step *)
  END;
  WHILE status = Cases.Ok DO
    status := Cases.Step(run, allowed, most);
    IF ~Append(path, Cases.Unsaved(run)) THEN status := FileFailed END
  END
RETURN status
END Solve;
END Search.
```

`variables` are those that the cases are made from: 6 of them give 2^6 cases. Choose them yourself, or take `Cases.Busiest(f, 6, variables)`.

`Cases.Step` does one turn. A case that reaches a limit is divided by one more variable. When all cases are finished, one question is left, that they are
enough. If that one reaches `limits.conflicts`, it gets twice as many, at least 100 more, until `most` is reached.
`limits.conflicts` keeps the raised number, and nothing else in `limits` is changed. Give each search a copy, as the program does, or the next one starts with more.
Which variable `Step` divides by may change in a later version. A record says which it was, so it can still be read.

| `Step` | Meaning |
|---|---|
| `Ok` | there is more to do: a case is finished or divided, or the last question gets more conflicts |
| `Unsatisfiable` | there is no model. `FullProof` is the proof |
| `Satisfiable` | `Model` is one, checked against the original formula |
| `LastUnfinished` | every case is finished, but not the last question. If `limits.conflicts` has reached `most`, call again with more. If not, the proof got longer than `limits.proofLength`, or the checker gave up. The first you can raise: 200 million characters take 800 MB, and twice as many twice that, so `Step` leaves it to you. Against the second only a new start with fewer variables helps. |
| `Unfinished` | the checker gave up on a case in which every variable has a value. `Step` can do no more. |
| `TooLarge` | the formula is too large for the solver or, without a model, for the checker. Smaller cases do not help. |
| `NoMemory` | with more memory free, go on from the record |
| `Internal` | a fault in this library |

So the loop comes to an end by itself, but it can take longer than anybody waits: each division makes one case more. To choose the variable yourself, call `NextWithin` and,
after `Unfinished` and only then, `Divide`.

**The file.** What `Resume` did not take must not be in the file when something is added behind it. So the program writes the file anew after `Ok` and `Truncated`, and touches it
after nothing else. `WriteText` writes beside the old file and then changes the names in one step: a crash in that moment leaves the old record whole, and perhaps a second file that
you can delete. A crash or a full disk in `Append` leaves a record that is cut at its end, and the next start repairs it. At most the last turn is lost, and it is done again in the same way.
**Only one program at a time** may use a file. If two do, both can report success, and the record is lost.
`WriteText` makes a new file in place of the old one: one that was only for reading is replaced all the same, a link becomes a file of its own, and only you may read and write the new one (0600).
A power cut can take more, for `Append` does not wait for the disk: call `Files.Sync` before `Close` if that matters.

When every case is finished, `Next` proves one thing more: that no model lies outside of the cases. So `Unsatisfiable` does not
rest on how the cases were made. `FullProof` puts all of it into one DRAT proof of the original formula, for `Proof.Check` or
any other checker. After `Satisfiable`, `Cases.Model` gives a model that was checked against the original formula.

The record is plain text. It begins with the formula in DIMACS, and has the literals and the proof of each finished case.
`Resume` compares the formula exactly and checks every proof again, so it takes about as long as the cases took to check. The checker reads a proof up to
the contradiction. Lines that somebody added behind it are taken as well, if they look like a proof: the answer is still right, but `Proof.Check` can refuse the `FullProof` of such a record.

| `Resume` | Meaning |
|---|---|
| `Ok` | all of the record was taken |
| `Truncated` | the end is missing, or everything, as in a first run. The complete entries were taken. Replace the file by `Cases.Record(run)` before you append to it. |
| `Foreign` | another formula, or no record. Nothing was taken. |
| `Corrupt` | an entry or its proof is wrong. Nothing was taken. |
| `Unfinished` | the proof checker reached its limit, in a case or in the last proof. Nothing was taken. That cannot happen with a record of the same version. Solve it anew from `Start`: more conflicts or `Divide` do not help. |
| `TooLarge`, `NoMemory` | as for `Proof.Check`. Nothing was taken. |

`Finished`, `Open` and `Current` tell how far it is.

A run keeps every proof, whatever `limits.proof` says. When one of them cannot grow, the program [traps](#what-traps), and that can come
before `NoMemory`. `Resume` goes on from the text you saved. In the memory a character takes 4 bytes, in the file one.

## Breaking symmetry

If pigeons, colours or vertices can change places and the formula still says the same, one order of them is enough to search.

```oberon
Breaking.Start(f, b);
status := Breaking.Sort(b, table, 9, 0, at);         (* 9 objects, sorted by the first variable of each *)
IF status = Breaking.Ok THEN verdict := Breaking.Solve(b, answer) END;
IF verdict = SAT.Unsatisfiable THEN ASSERT(Proof.Check(f, answer.proof, at) = Proof.Ok) END     (* f, the original *)
```

The table is a `List` with a row for each object and in it the object's variables. Swapping two objects exchanges what is in the
same places of their rows. For the vertices of a graph, row u has the variable of the edge from u to v at place v, and 0 for the
edge from u to itself. `Sort` adds clauses that ask for the objects with a true key to come first.

| `Sort` | Meaning |
|---|---|
| `Ok` | the formula with the order is ready |
| `NotInterchangeable` | swapping rows `at` and `at + 1` changes the formula. The clauses themselves are compared, so write "at most one" as pairs: `AtMostOne` for more than five literals adds variables that belong to no object. |
| `TooLarge` | the proof would get more than `MaxLines` lines, 20 million, the clauses take more than 2^31 numbers, or the new ones do not fit into `Formula.MaxLength` |
| `NoMemory` | there is no memory to compare the clauses. `FullProof` has no status and [traps](#what-traps) |

A second `Sort` is possible if the formula with the first order is still the same after its swaps. For pigeons: the pigeons by hole 1, then
the other holes by the first pigeon.

When `Solve` is `Undecided`, the reason can come from the check of the proof as well: `ProofLimit` when the checker used up its steps, and then a larger
`proofLength` does not help, or `TooLarge` and `NoMemory` as in [Checking](#checking).

The answer is for the original formula. A model satisfies it, and the proof is plain DRAT for it, in which the order is derived step by step, so the
checker trusts nothing new. `Breaking.Formula(b, g)` gives the formula with the orders for `Cases` or another solver, and
`Breaking.FullProof(b, proof)` turns any DRAT proof for `g`, such as `Cases.FullProof(run)`, into one for the original. Without that step
the proof is about `g` only.

The price is a longer proof. One sort of n objects adds n(n-1)/2 (4T + 8V + 9) + 9(n-1)(n-2)/2 lines, where one swap touches T clauses and moves V
variables. `Breaking.Lines(b)` gives the number. T grows with n as well: for R(s, t) on n vertices the total grows like n to the power of
m + 1, where m is the larger of s and t. For R(5,5) on 43 vertices that would be more than a thousand million lines, so `Sort` says `TooLarge`.

| No model | Conflicts without | with order | Characters of proof without | with order |
|---|---|---|---|---|
| 7 pigeons, 6 holes, two sorts | 1,465 | 72 | 57 thousand | 176 thousand |
| 8 pigeons, 7 holes, two sorts | 12,457 | 235 | 1.2 million | 321 thousand |
| 9 pigeons, 8 holes, two sorts | above 100,000 | 1,297 | | 612 thousand |
| 4 colours for a graph of 23 vertices that needs 5 | 6,180 | 839 | 528 thousand | 139 thousand |
| R(3,4) <= 9 | 18,255 | 299 | 1.2 million | 452 thousand |
| R(3,5) <= 14 | above 100,000 | 18,921 | | 21.9 million |

It does not help to find a model: for the 13 vertices of R(3,5) > 13 the search took 1,095 conflicts instead of 86. Pigeons still get harder
quickly, five to nine times for each one more, and the order of one variable each is far from all of the symmetry that a graph has.

## Linear programs

```oberon
ASSERT(Program.Parse("""
  variables bread cake
  maximize 3 bread + 5 cake
  bread + 2 cake <= 40           # hours
  3/2 bread + cake <= 45
  bread >= 0
  0 <= cake <= 15
  """, p, at) = Program.Ok);
ASSERT(Optimum.Solve(p, answer) = Optimum.Optimal);
text := Rational.Format(answer.value);               (* "225/2" *)
Rationals.Get(answer.point, 0, x);                   (* the first variable: 25 *)
ASSERT(Certificate.Check(p, answer) = Certificate.Ok)
```

All numbers are fractions, and nothing is ever rounded. A variable may be below 0 unless you say otherwise. Without `maximize` or
`minimize` any point will do.

You can also add to a program step by step: `Variable(p, name)`, `Add(p, "x <= 3", at)`, `Largest`, `Least`, or from numbers with
`AddTerm(sum, factor, variable)` and `Constrain(p, sum, Program.AtMost, right)`. Constraints are numbered from 1 in the order in
which they were added. `0 <= x <= 5` is two.

| Verdict | What proves it, in `answer` |
|---|---|
| `Optimal` | `point`, and `factors` for the constraints in `used`. Added up with these factors, the constraints say that no point is better. |
| `Infeasible` | `factors` with which the constraints add up to something false, such as 0 <= -1 |
| `Unbounded` | `point`, and `ray`: a direction in which you can go for ever and the value gets better |
| `Undecided` | `reason`: `StepLimit`, `DepthLimit`, `NoMemory` or `Internal`. With many splits the certificate can [run out of memory with a trap](#what-traps) before `NoMemory` |

For an optimal answer the factor of a constraint is also its price: how much the value changes for each unit on the right side, as
long as the change is small and the best corner is not shared by more constraints than it needs.

### Whole values

A line `integers bread cake`, or `Program.MakeInteger`, asks for whole values. The proof is then a tree. Each split says that a
variable is at most k, or at least k + 1. Each leaf adds up constraints and splits to show that it has no point or none that is
better. `Certificate.Format` writes it like this:

```text
optimal 3
point 2 3
split x >= 2
bound
factor 1 of constraint 2
factor -2 of split 1
else x <= 1
bound
factor -1 of constraint 1
factor 2 of split 1
```

This is for `maximize y` with `2 x - y >= 0`, `2 x + y <= 7` and whole values for `x`.

Two things need no split. `2 x + 4 y <= 7` between whole values says no more than `2 x + 4 y <= 6`; a factor for it is written `rounded by 2`.
And `2 x + 2 y = 3` has no whole values, because 2 divides the left side and not the right one. The proof is

```text
infeasible
no whole value
factor 1/2 of constraint 1
and
factor -1/2 of constraint 1
```

The first sum says `x + y <= 3/2`, so at most 1. The second says `-x - y <= -3/2`, so at most -2. Both cannot be. The same is looked for
after a split. Variables with bounds may go to the right side: `4 x + 4 y + z = 3` with `z` from 0 to 1 has no whole values either, because
`x + y` would lie from 1/2 to 3/4.

Give every variable with whole values bounds all the same. What only several equations together forbid is not seen in this way. Then the search can go on for ever, and ends as `Undecided` with `StepLimit`, or with `DepthLimit` after a million
splits above each other. The tree can also be very large even for a small program.

### Trust

Without whole values `Optimum` always ends. It has run the checker before it gives you an answer. `Certificate` is short, and shares only the program
itself and the arithmetic of `@oberon/bignum` with the solver. `Certificate.Format` writes the answer as text for other checkers.
`Optimum` is meant for programs of up to some hundred variables and constraints, where an exact answer with a proof matters more than speed. All
numbers are fractions, and they get longer as a program grows. The size alone does not tell how long it takes: a program with few terms can still lead to long fractions.

For thousands of variables take a solver with floating-point numbers. That the search is done with such numbers and only its last step
exactly, is planned in [TODO.md](../TODO.md).

## What has no certificate

Cliques, colourings, renamings, automorphisms and models can be checked from the result alone, and that a formula has no model
can be checked from its proof. These answers cannot. They rest on this program being right:

- `Different` from `Symmetry.Isomorphic`, and `FALSE` from `Match`;
- that the generators of `Symmetry.Analyse` give all automorphisms, and so the order of the group and the orbits;
- that a `Catalogue` is complete. The count in a second way uses the same orders of groups, so it finds mistakes but proves nothing;
- that a clique is the largest, and the count of cliques.

If you need a proof of such a thing, write it as a formula and let `SAT` and `Proof` settle it.

## What traps

A vertex the graph does not have, a loop in an undirected graph, a directed graph where only undirected ones are accepted, a
member below 0 or above `MaxMember`, a list position that is not there, the literal 0, a list of colours of another
length than the graph, a size below 1 for `Catalogue`, a table for `Breaking.Sort` that has no equal rows, an unknown variable or an object without a key, a variable that a case of `Cases` cannot be split by, a model or a full proof that is not there, a name with a character that
is not allowed, and more
variables or literals than `Formula` can hold. Text from outside never traps.

When memory runs out, the statuses `NoMemory` cover the tables of the solvers. `TooLarge` says that a table has 2^31 - 1 numbers, 8 GiB, and no place of 32 bits is left. A `STRING` or a list that cannot grow still
traps: the proofs of `SAT`, `Breaking` and `Cases`, and the certificates of `Optimum`. With a long search that can come before `NoMemory`. `tests/discrete-memory` tries both sides of the limit. It needs a bound on memory: see its first lines.

## What was checked

On macOS arm64. The expected answers in the tests were made once, by short programs that share nothing with the library and try every case; they are in the history up to commit 8b28cb9, under `tests/tools`.

Cliques, independent sets and components: against trying every subset, for all graphs with up to 6
vertices and random ones with up to 14. The solver: against whole truth tables, for all sets of up to 3 clauses over
3 variables and random formulas with up to 20. Symmetry: against every permutation, for all graphs with up to 6
vertices, small directed ones with loops and small coloured ones, and the published numbers of graphs up to 8.
Catalogues: against every graph with up to 7 vertices, and published numbers.
Cases: against trying all values, with every cut and a change at every character of a record.
Linear programs: against exact elimination and, for polytopes, every corner.
Orders of like objects: against trying all values, for random formulas with 2 to 4 objects, with every claim of symmetry decided a second time by
comparing all clauses. The proofs for the original formulas were also accepted by a second checker.
Integer programs: against every choice of whole values in a box. The certificates of both were also accepted by a second checker.
No other SAT solver or checker was at hand to compare with.
