module Main (main) where

import qualified Data.Set as Set
import Triple
import GraphOps

foo :: Graph
foo = Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/age",  IntLit 25)
  , (URI "http://example.org/alice", URI "http://example.org/ont/city", StrLit "London")
  , (URI "http://example.org/bob",   URI "http://example.org/ont/age",  IntLit 30)
  ]

bar :: Graph
bar = Set.fromList
  [ (URI "http://example.org/bob",   URI "http://example.org/ont/age",  IntLit 30)   -- duplicate of foo
  , (URI "http://example.org/carol", URI "http://example.org/ont/age",  IntLit 19)
  , (URI "http://example.org/carol", URI "http://example.org/ont/city", StrLit "Paris")
  ]

baz :: Graph
baz = Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/hasAge", IntLit 25)   -- keep
  , (URI "http://example.org/bob",   URI "http://example.org/ont/hasAge", IntLit 19)   -- drop (< 21)
  , (URI "http://example.org/carol", URI "http://example.org/ont/hasAge", IntLit 40)   -- keep
  , (URI "http://example.org/dave",  URI "http://example.org/ont/name",   StrLit "D")  -- drop (wrong predicate)
  , (URI "http://example.org/eve",   URI "http://example.org/ont/hasAge", StrLit "40") -- drop (object is a string, not int)
  ]

qux :: Graph
qux = Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/studiesAt", URI "http://example.org/uos")   -- keep
  , (URI "http://example.org/bob",   URI "http://example.org/ont/worksFor", URI "http://example.org/uos")   -- keep
  , (URI "http://example.org/carol", URI "http://example.org/ont/hasAge", URI "http://example.org/uos")   -- drop
  , (URI "http://example.org/dave",  URI "http://example.org/ont/studiesAt",   StrLit "D")  -- drop 
  , (URI "http://example.org/eve",   URI "http://example.org/ont/worksFor", URI "http://example.org/uob") -- drop 
  ]

quux :: Graph
quux = Set.fromList
  [ (URI "item1", URI "http://example.org/ont/price", IntLit 10)
  , (URI "item1", URI "http://example.org/ont/price", IntLit 25)
  , (URI "item1", URI "http://example.org/ont/price", IntLit 15)

  , (URI "item2", URI "http://example.org/ont/price", IntLit 5)
  , (URI "item2", URI "http://example.org/ont/price", IntLit 30)

  , (URI "item3", URI "http://example.org/ont/price", IntLit 7)

  -- noise (should be ignored)
  , (URI "item1", URI "other", IntLit 999)
  , (StrLit "notURI", URI "http://example.org/ont/price", IntLit 100)
  ]

xyzzy :: Graph
xyzzy = Set.fromList
  [ (URI "A", URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "B")
  , (URI "C", URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "B")
  , (URI "D", URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "E")
  ]

plugh :: Graph
plugh = Set.fromList
  [ (URI "B", URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "X")
  , (URI "B", URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "Y")
  , (URI "E", URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "Z")
  ]


printGraph :: Graph -> IO ()
printGraph g = mapM_ (putStrLn . renderTriple) (Set.toAscList g)

main :: IO ()
main = printGraph (task5 xyzzy plugh)