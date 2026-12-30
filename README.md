<div align="center">

# Tortoise

**A Haskell command-line interpreter for querying RDF graphs stored in Turtle files.**

[![Quick Start](https://img.shields.io/badge/Quick_Start-Try_Tortoise-0A6B5C?style=for-the-badge&logo=haskell&logoColor=white)](#quick-start)
![Haskell](https://img.shields.io/badge/Language-Haskell-141A16?style=for-the-badge&logo=haskell&logoColor=white)
![RQL](https://img.shields.io/badge/Query_Language-RQL-0A6B5C?style=for-the-badge)
![License BSD-3](https://img.shields.io/badge/License-BSD--3-24292F?style=for-the-badge)

**[Quick start](#quick-start)** · [RQL reference](#rql-reference)

*Group 10 coursework project for University of Southampton Programming Language Concepts.*

</div>

Tortoise is a Haskell command-line interpreter for querying RDF graphs stored in Turtle files. Its query language, RQL, supports graph set operations, filters, aggregation, and inference by joining triples.

Group 10 built Tortoise for the University of Southampton’s Programming Language Concepts coursework. This GitHub copy preserves the team’s original commits. [Original GitLab repository](https://git.soton.ac.uk/plc-group10/group10-plc)

## Quick start

Install [Haskell Stack](https://docs.haskellstack.org/) and run these commands from your terminal.

```sh
git clone https://github.com/adiboioioi/tortoise.git
cd tortoise
stack build
stack exec -- tortoise t8.rql
```

[`t8.rql`](t8.rql) loads [`foo.ttl`](foo.ttl), keeps triples that identify a person, and prints the result.

```text
LOAD foo AS f
result = FILTER f WHERE PREDICATE = <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> AND OBJECT = <http://xmlns.com/foaf/0.1/Person>
PRINT result
```

```text
<http://example.org/alice> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://xmlns.com/foaf/0.1/Person> .
<http://example.org/bob> <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://xmlns.com/foaf/0.1/Person> .
```

`LOAD` takes a file name without the `.ttl` extension and resolves it from the current working directory. `PRINT` emits one triple per line in a stable order. The interpreter expands Turtle prefixes and removes duplicate triples. Its output uses an N-Triples-style format with bare integer values.

## RQL reference

Use `LOAD <name> AS <graph>` to read a Turtle file, `<graph> = <expression>` to store a result, and `PRINT <graph>` to display it. Comments start with `--`.

| Expression | Result |
| --- | --- |
| `UNION a b` | Triples in either graph. |
| `INTERSECT a b` | Triples shared by both graphs. |
| `DIFFERENCE a b` | Triples in `a` that are absent from `b`. |
| `FILTER a WHERE condition` | Triples that match the condition. |
| `MAX a` | The triple with the largest integer object for each subject and predicate pair. |
| `MAX a WHERE condition GROUPBY field` | The triple with the largest object in each group after filtering. |
| `INFER a b` | Join URI triples where an object in `a` matches a subject in `b`. The result uses the subject and predicate from `a` and the object from `b`. |
| `INFER a b USING <p1> <p2>` | Join triples with predicate `p1` in `a` and predicate `p2` in `b`. The result keeps `p1`. |

Conditions use `SUBJECT`, `PREDICATE`, or `OBJECT`. Use `=` and `NEQ` to compare URIs, strings, or integers. Use `GT`, `>=`, `LT`, and `LTE` for integer comparisons. Combine conditions with `NOT`, `AND`, and `OR`, and use parentheses to group them.

More examples include [union and difference](t6.rql), [compound filters](t7.rql), and [inference with `owl:sameAs`](t9.rql).

## Adrian’s contributions

Chi Yin Ning (Adrian) authored [18 commits in the original project](https://github.com/adiboioioi/tortoise/commits/0b4b2348afff4d619387aadaed4d8c96c229ab21/?author=adiboioioi), including one merge.

- Wrote the first Alex lexer and Happy grammar, defined the parser’s syntax tree, and connected both to a command-line prototype. [Lexer](https://github.com/adiboioioi/tortoise/commit/7e92f4dcaeeefa10a7d1ca35f34c0f78d82afcb2) · [Grammar](https://github.com/adiboioioi/tortoise/commit/588903391ca80f2d2c85839ba83c7db998144218) · [CLI](https://github.com/adiboioioi/tortoise/commit/73a80b714d24e66dfffd18752e2713947a6d84a7)
- Generalized `MAX` to work across predicates and `INFER` to join triples through a shared URI. [Graph operations](https://github.com/adiboioioi/tortoise/commit/3293a76290db58b082638d26bc96e9999dcd3862)
- Wrote five RQL queries for tasks 6–10 and updated their Turtle fixtures. [Example queries](https://github.com/adiboioioi/tortoise/commit/0b4b2348afff4d619387aadaed4d8c96c229ab21)

## License

See [LICENSE](LICENSE).
