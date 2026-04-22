module Evaluator
  ( runProgram
  ) where


import qualified Data.Map.Strict as Map
import qualified Data.Set as Set
import Data.Map.Strict (Map)
import Parser (Statement(..), Expr(..), Condition(..), Field(..), Value(..))
import Triple
import GraphOps
import TurtleParser (parseTurtleFile)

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
  Union v1 v2       -> unionGraphs (look v1) (look v2)
  Intersect v1 v2   -> intersectGraphs (look v1) (look v2)
  Difference v1 v2  -> differenceGraphs (look v1) (look v2)
  Max v              -> maxPrice (look v)
  MaxWhere v c f     -> maxByCondition (evalCondition c) (fieldTerm f) (look v)
  Infer v1 v2        -> inferSubclass (look v1) (look v2)
  InferUsing v1 v2 p1 p2 -> inferUsingPredicates (URI p1) (URI p2) (look v1) (look v2)
  Filter v c         -> Set.filter (evalCondition c) (look v)
  where
    look v = Map.findWithDefault Set.empty v env

evalCondition :: Condition -> Triple -> Bool
evalCondition cond triple = case cond of
  Eq  f v      -> fieldTerm f triple == valueTerm v
  Neq f v      -> fieldTerm f triple /= valueTerm v
  Ge  f n      -> case fieldTerm f triple of
                    IntLit m -> m >= fromIntegral n
                    _        -> False
  Gt  f n      -> case fieldTerm f triple of
                    IntLit m -> m > fromIntegral n
                    _        -> False
  Le  f n      -> case fieldTerm f triple of
                    IntLit m -> m <= fromIntegral n
                    _        -> False
  Lt  f n      -> case fieldTerm f triple of
                    IntLit m -> m < fromIntegral n
                    _        -> False
  Not c        -> not (evalCondition c triple)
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
loadTurtle fp = do
  result <- parseTurtleFile fp
  case result of
    Left err    -> error ("Turtle parse error in " ++ fp ++ ":\n" ++ err)
    Right graph -> pure graph