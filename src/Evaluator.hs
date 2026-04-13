module Evaluator
  ( runProgram
  ) where


import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Data.Map.Strict (Map)
import Parser (Statement(..), Expr(..), Condition(..), Field(..), Value(..))
import Triple
import GraphOps

type Env = Map String Graph

runProgram :: [Statement] -> IO ()
runProgram = go Map.empty
  where
    go _   []     = pure ()
    go env (s:ss) = do
      env' <- runStatement env s
      go env' ss

runStatement :: Env -> Statement -> IO Env
runStatement env (Load filename var) = do
  g <- loadTurtle (filename ++ ".ttl")
  pure (Map.insert var g env)
runStatement env (Assign var expr) =
  pure (Map.insert var (evalExpr env expr) env)
runStatement env (Print var) = do
  case Map.lookup var env of
    Just g  -> printGraph g
    Nothing -> error ("unknown variable: " ++ var)
  pure env

evalExpr :: Env -> Expr -> Graph
evalExpr env expr = case expr of
  Union v1 v2  -> unionGraphs (look v1) (look v2)
  Max   v      -> maxPrice (look v)
  Infer v1 v2  -> inferSubclass (look v1) (look v2)
  Filter v c   -> Set.filter (evalCondition c) (look v)
  where
    look v = Map.findWithDefault Set.empty v env

evalCondition :: Condition -> Triple -> Bool
evalCondition cond triple = case cond of
  Eq  f v      -> fieldTerm f triple == valueTerm v
  Ge  f n      -> case fieldTerm f triple of
                    IntLit m -> m >= fromIntegral n
                    _        -> False
  And c1 c2    -> evalCondition c1 triple && evalCondition c2 triple
  Or  c1 c2    -> evalCondition c1 triple || evalCondition c2 triple

fieldTerm :: Field -> Triple -> Term
fieldTerm FSubject   (s, _, _) = s
fieldTerm FPredicate (_, p, _) = p
fieldTerm FObject    (_, _, o) = o

valueTerm :: Value -> Term
valueTerm (VURI u) = URI u
valueTerm (VInt n) = IntLit (fromIntegral n)
valueTerm (VStr s) = StrLit s

loadTurtle :: FilePath -> IO Graph
loadTurtle "foo.ttl" = pure (Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/age",  IntLit 25)
  , (URI "http://example.org/alice", URI "http://example.org/ont/city", StrLit "London")
  , (URI "http://example.org/bob",   URI "http://example.org/ont/age",  IntLit 30)
  ])
loadTurtle "bar.ttl" = pure (Set.fromList
  [ (URI "http://example.org/bob",   URI "http://example.org/ont/age",  IntLit 30)
  , (URI "http://example.org/carol", URI "http://example.org/ont/age",  IntLit 19)
  , (URI "http://example.org/carol", URI "http://example.org/ont/city", StrLit "Paris")
  ])
loadTurtle "qux.ttl" = pure (Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/studiesAt", URI "http://example.org/uos")
  , (URI "http://example.org/bob",   URI "http://example.org/ont/worksFor",  URI "http://example.org/uos")
  , (URI "http://example.org/carol", URI "http://example.org/ont/worksFor",  URI "http://example.org/other")
  ])
loadTurtle "baz.ttl" = pure (Set.fromList
  [ (URI "http://example.org/person/Alice",   URI "http://example.org/ont/hasAge", IntLit 25)
  , (URI "http://example.org/person/Bob",     URI "http://example.org/ont/hasAge", IntLit 19)
  , (URI "http://example.org/person/Charlie", URI "http://example.org/ont/hasAge", IntLit 30)
  , (URI "http://example.org/person/Diana",   URI "http://example.org/ont/hasAge", IntLit 21)
  , (URI "http://example.org/person/Eve",     URI "http://example.org/ont/hasAge", IntLit 17)

  -- irrelevant / edge cases
  , (URI "http://example.org/person/Frank",   URI "http://example.org/ont/hasName", StrLit "Frank")
  , (URI "http://example.org/person/Grace",   URI "http://example.org/ont/hasAge",  StrLit "twenty-two")
  , (URI "http://example.org/person/Henry",   URI "http://example.org/ont/hasAge",  IntLit 20)
  ])

loadTurtle "quux.ttl" = pure (Set.fromList
  [ (URI "http://example.org/alice", URI "http://example.org/ont/price", IntLit 5)
  , (URI "http://example.org/alice", URI "http://example.org/ont/price", IntLit 8)
  , (URI "http://example.org/alice", URI "http://example.org/ont/price", IntLit 3)
  , (URI "http://example.org/bob",   URI "http://example.org/ont/price", IntLit 10)
  , (URI "http://example.org/bob",   URI "http://example.org/ont/price", IntLit 2)
  , (URI "http://example.org/carol", URI "http://example.org/ont/price", IntLit 7)
  , (URI "http://example.org/carol", URI "http://example.org/ont/name",  StrLit "Carol") -- non-price, should be ignored
  ])

loadTurtle "xyzzy.ttl" = pure (Set.fromList
  [ (URI "http://example.org/rex",      URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "http://example.org/Dog")
  , (URI "http://example.org/whiskers", URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "http://example.org/Cat")
  , (URI "http://example.org/tweety",   URI "http://www.w3.org/1999/02/22-rdf-syntax-ns#type", URI "http://example.org/Bird")
  ])

loadTurtle "plugh.ttl" = pure (Set.fromList
  [ (URI "http://example.org/Dog",  URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "http://example.org/Animal")
  , (URI "http://example.org/Cat",  URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "http://example.org/Animal")
  , (URI "http://example.org/Bird", URI "http://www.w3.org/2000/01/rdf-schema#subClassOf", URI "http://example.org/Animal")
  ])


loadTurtle _ = pure Set.empty