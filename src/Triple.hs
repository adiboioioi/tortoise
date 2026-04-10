module Triple
  ( Term(..)
  , Triple
  , Graph
  , renderTerm
  , renderTriple
  ) where
    
import Data.Set (Set)

data Term   = StrLit String | IntLit Integer | URI String
    deriving (Eq, Ord, Show)

type Triple = (Term, Term, Term)

type Graph  = Set Triple

renderTerm :: Term -> String
renderTerm (URI s)       = "<" ++ s ++ ">"
renderTerm (IntLit x)    = show x
renderTerm (StrLit s)    = "\"" ++ s ++ "\"" 

renderTriple :: Triple -> String
renderTriple (sub, pre, obj)  = 
    renderTerm sub ++ " " ++ renderTerm pre ++ " " ++ renderTerm obj ++ " ."