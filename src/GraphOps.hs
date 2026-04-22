module GraphOps
  ( unionGraphs
  , intersectGraphs
  , differenceGraphs
  , maxPrice
  , maxByCondition
  , inferSubclass
  , inferUsingPredicates
  , printGraph
  ) where

import qualified Data.Set as Set
import Data.List (maximumBy)
import Data.Ord (comparing)
import Triple

unionGraphs :: Graph -> Graph -> Graph
unionGraphs = Set.union

maxPrice :: Graph -> Graph
maxPrice g =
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

inferSubclass :: Graph -> Graph -> Graph
inferSubclass g1 g2 =
  Set.fromList
    [ (x, URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", z)
    | (x, URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", y) <- Set.toList g1
    , (y2, URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", z) <- Set.toList g2
    , y == y2
    ]

intersectGraphs :: Graph -> Graph -> Graph
intersectGraphs = Set.intersection

differenceGraphs :: Graph -> Graph -> Graph
differenceGraphs = Set.difference

maxByCondition :: (Triple -> Bool) -> (Triple -> Term) -> Graph -> Graph
maxByCondition cond keyFn g =
  Set.fromList
    [ maximumBy (comparing third) xs
    | k <- keys
    , let xs = filter (\t -> cond t && keyFn t == k) triples
    , not (null xs)
    ]
  where
    triples = Set.toList g
    keys    = Set.toList (Set.fromList [ keyFn t | t <- triples, cond t ])
    third (_, _, c) = c

inferUsingPredicates :: Term -> Term -> Graph -> Graph -> Graph
inferUsingPredicates pred1 pred2 g1 g2 =
  Set.fromList
    [ (x, pred1, z)
    | (x, p1, y)  <- Set.toList g1
    , (y2, p2, z) <- Set.toList g2
    , p1 == pred1
    , p2 == pred2
    , y == y2
    ]

printGraph :: Graph -> IO ()
printGraph g = mapM_ (putStrLn . renderTriple) (Set.toAscList g)