# Tortoise

A domain-specific programming language for querying and manipulating RDF graphs in Turtle format.

## Build
stack build

## Run 
stack exec -- tortoise <program.rql>

The interpreter expects any `.ttl` files referenced by the program to be in the current working directory.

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
- `MAX <var>` — for each subject with a price predicate, keep only the maximum
- `MAX <var> WHERE <condition> GROUPBY <field>` — generalised aggregation
- `INFER <var> <var>` — infer rdf:type triples via rdfs:subClassOf chains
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