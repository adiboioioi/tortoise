# Tortoise

A Haskell interpreter for a small query language that reads RDF graphs from Turtle files, combines and filters them, and prints results as N-Triples.

Tortoise was built by Group 10 for the University of Southampton's Programming Language Concepts coursework. This copy preserves the team’s original commit history. [Original GitLab repository](https://git.soton.ac.uk/plc-group10/group10-plc).

## Build and run

From the repository root, use [Stack](https://docs.haskellstack.org/) to build the interpreter and run the included union example.

```sh
stack build
stack exec -- tortoise t1.rql
```

The interpreter looks for the program’s `.ttl` files in the current working directory.

## Adrian’s contributions

Chi Yin Ning (Adrian) authored 18 commits in the original history, including one merge commit.

- Wrote the initial Alex lexer and Happy grammar, including the AST and parser actions, and wired them into a command-line prototype. [Lexer](https://github.com/adiboioioi/tortoise/commit/7e92f4d) · [Grammar](https://github.com/adiboioioi/tortoise/commit/5889033) · [CLI](https://github.com/adiboioioi/tortoise/commit/73a80b7)
- Generalized `MAX` and `INFER`. `MAX` selects the largest integer object per subject and predicate. `INFER` joins URI triples on a shared resource. [Graph operations](https://github.com/adiboioioi/tortoise/commit/3293a76)
- Wrote the RQL examples for tasks 6–10 and updated their Turtle fixtures. [Example queries](https://github.com/adiboioioi/tortoise/commit/0b4b234)

## Language Overview

Programs are a sequence of statements, one per line. Comments start with `--`.

### Statements

- `LOAD <filename> AS <var>` — load a Turtle file into a variable
- `<var> = <expression>` — assign the result of an expression to a variable
- `PRINT <var>` — output a graph in canonical N-Triples format

### Expressions

- `UNION <var> <var>` — combine two graphs, removing duplicates
- `INTERSECT <var> <var>` — triples present in both graphs
- `DIFFERENCE <var> <var>` — triples in the first graph but not the second
- `FILTER <var> WHERE <condition>` — keep triples matching a condition
- `MAX <var>` — keep the triple with the largest integer object for each subject and predicate
- `MAX <var> WHERE <condition> GROUPBY <field>` — generalised aggregation
- `INFER <var> <var>` — join two URI triples where the first object matches the second subject, keeping the first predicate
- `INFER <var> <var> USING <predicate1> <predicate2>` — generalised inference with custom predicates

### Conditions

Conditions reference parts of a triple using `SUBJECT`, `PREDICATE`, or `OBJECT`:

- `PREDICATE = <http://example.org/ont/hasAge>` — field equals a URI
- `OBJECT >= 21` — field greater than or equal to an integer
- `OBJECT GT 10` — field greater than an integer
- `OBJECT LT 5` — field less than an integer
- `OBJECT LTE 100` — field less than or equal to an integer
- `SUBJECT NEQ <http://example.org/alice>` — field not equal to a value
- `<condition> AND <condition>` — both must hold
- `<condition> OR <condition>` — either must hold
- `NOT <condition>` — negation
- `(<condition>)` — grouping for precedence

## Output Format

All output is in canonical N-Triples: one triple per line, fully expanded URIs, sorted lexicographically with delimiters included, duplicates removed.

## Language Design

The syntax was loosely inspired by SPARQL's SELECT/WHERE structure, adapted for a simpler RDF query context.
