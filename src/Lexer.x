{ module Tokens where }

%wrapper "basic"

$digit = 0-9
$alpha = [a-zA-Z]

tokens :-

  $white+                      ;
  "--".*                       ;

  "LOAD"                       { \s -> TokenLoad }
  "AS"                         { \s -> TokenAs }
  "UNION"                      { \s -> TokenUnion }
  "INTERSECT"                  { \s -> TokenIntersect }
  "DIFFERENCE"                 { \s -> TokenDifference }
  "FILTER"                     { \s -> TokenFilter }
  "WHERE"                      { \s -> TokenWhere }
  "AND"                        { \s -> TokenAnd }
  "OR"                         { \s -> TokenOr }
  "NOT"                        { \s -> TokenNot }
  "MAX"                        { \s -> TokenMax }
  "GROUPBY"                    { \s -> TokenGroupBy }
  "INFER"                      { \s -> TokenInfer }
  "USING"                      { \s -> TokenUsing }
  "PRINT"                      { \s -> TokenPrint }
  "SUBJECT"                    { \s -> TokenSubject }
  "PREDICATE"                  { \s -> TokenPredicate }
  "OBJECT"                     { \s -> TokenObject }
  "LT"                         { \s -> TokenLESS }
  "LTE"                        { \s -> TokenLESSEQ }
  "GT"                         { \s -> TokenGREATER }
  "NEQ"                        { \s -> TokenNOTEQ }

  "<" [^>]* ">"                { \s -> TokenURL (init (tail s)) }
  \" [^\"]* \"                 { \s -> TokenStr (init (tail s)) }
  $digit+                      { \s -> TokenInt (read s) }

  ">="                         { \s -> TokenGREATEREQUAL }
  "="                          { \s -> TokenEQUAL }
  "("                          { \s -> TokenLeftBracket }
  ")"                          { \s -> TokenRightBracket }

  $alpha [$alpha $digit \_]*   { \s -> TokenVar s }

{
data Token
  = TokenLoad
  | TokenAs
  | TokenUnion
  | TokenIntersect
  | TokenDifference
  | TokenFilter
  | TokenWhere
  | TokenAnd
  | TokenOr
  | TokenNot
  | TokenMax
  | TokenGroupBy
  | TokenInfer
  | TokenUsing
  | TokenPrint
  | TokenSubject
  | TokenPredicate
  | TokenObject
  | TokenURL String
  | TokenStr String
  | TokenInt Int
  | TokenVar String
  | TokenEQUAL
  | TokenGREATEREQUAL
  | TokenLeftBracket
  | TokenRightBracket
  | TokenLESS
  | TokenLESSEQ
  | TokenGREATER
  | TokenNOTEQ
  deriving (Eq, Show)
}