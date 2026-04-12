module GraphOps
  ( task1,
    task2,
    task3,
    task4,
    task5,
    printGraph
  ) where

import qualified Data.Set as Set
import Data.List (maximumBy)
import Data.Ord (comparing)
import Triple

task1 :: Graph -> Graph -> Graph
task1 = Set.union

task2 :: Graph -> Graph
task2 = Set.filter keep
    where
        keep (_, pre, IntLit obj) = pre == URI "http://example.org/ont/hasAge" && obj >= 21
        keep _                    = False

task3 :: Graph -> Graph
task3 = Set.filter keep
    where
        keep (_, pre, obj) = 
            (pre == URI "http://example.org/ont/studiesAt" || pre == URI "http://example.org/ont/worksFor")
             && obj == URI ("http://example.org/uos")

task4 :: Graph -> Graph
task4 g =
  Set.fromList
    [ maximumBy (comparing third) xs
    | s <- subjects
    , let xs = filter (\(s',p,_) ->
                s' == s &&
                p == URI "http://example.org/ont/price") triples
    , not (null xs)
    ]
  where
    triples = Set.toList g

    subjects =
      Set.toList (Set.fromList [ s | (s,_,_) <- triples ])

    third (_,_,c) = c

task5 :: Graph -> Graph -> Graph
task5 g1 g2 =
  Set.fromList
    [ (x, URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", z)
    | (x, URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", y) <- Set.toList g1
    , (y2, URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", z) <- Set.toList g2
    , y == y2
    ]

printGraph :: Graph -> IO ()
printGraph g = mapM_ (putStrLn . renderTriple) (Set.toAscList g)