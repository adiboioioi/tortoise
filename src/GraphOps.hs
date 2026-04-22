module GraphOps
  ( unionGraphs
  , intersectGraphs
  , differenceGraphs
  , maxValue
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

maxValue :: Graph -> Graph
maxValue g =
  Set.fromList
    [ maximumBy (comparing third) group
    | (s, p) <- Set.toList subjectPredicatePairs
    , let group = [ t | t@(s', p', o) <- triples, s' == s, p' == p, isIntLit o ]
    , not (null group)
    ]
  where
    triples = Set.toList g
    subjectPredicatePairs = Set.fromList [ (s, p) | (s, p, _) <- triples ]
    third (_, _, o) = o
    isIntLit (IntLit _) = True
    isIntLit _          = False

inferSubclass :: Graph -> Graph -> Graph
inferSubclass g1 g2 =
  Set.fromList
    [ (x, p1, z)
    | (x, p1, y)   <- Set.toList g1
    , (y', _, z) <- Set.toList g2
    , y == y'
    , isResource x && isResource y && isResource z
    ]
  where
    isResource (URI _) = True
    isResource _       = False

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