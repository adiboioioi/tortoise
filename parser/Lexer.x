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
  "FILTER"                     { \s -> TokenFilter }
  "WHERE"                      { \s -> TokenWhere }
  "AND"                        { \s -> TokenAnd }
  "OR"                         { \s -> TokenOr }
  "MAX"                        { \s -> TokenMax }
  "INFER"                      { \s -> TokenInfer }
  "PRINT"                      { \s -> TokenPrint }
  "SUBJECT"                    { \s -> TokenSubject }
  "PREDICATE"                  { \s -> TokenPredicate }
  "OBJECT"                     { \s -> TokenObject }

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
  | TokenFilter
  | TokenWhere
  | TokenAnd
  | TokenOr
  | TokenMax
  | TokenInfer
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
  deriving (Eq, Show)
}