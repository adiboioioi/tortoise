{ module Tokens where }
%wrapper "basic" 
$digit = 0-9     
$alpha = [a-zA-Z]

tokens :-
$white+                     ;
"--".*                      ;
"LOAD"      { \s -> TokenLoad }
"AS"        { \s -> TokenAs }
"UNION"     { \s -> TokenUnion }
"FILTER"    { \s -> TokenFilter }
"WHERE"     { \s -> TokenWhere }
"AND"       { \s -> TokenAnd }
"MAX"       { \s -> TokenMax }
"INFER"     { \s -> TokenInfer }
"PRINT"     { \s -> TokenPrint }
"<" [^>]* ">"   { \s -> TokenURL (init (tail s)) }
$digit+     { \s -> TokenInt (read s) }
">="        { \s -> TokenGREATEREQUAL }
"="         { \s -> TokenEQUAL }
"("         { \s -> TokenLeftBracket }
")"         { \s -> TokenRightBracket }
$alpha [$alpha $digit \_]*   { \s -> TokenVar s }

{ 
data Token = 
    TokenLoad
  | TokenAs
  | TokenUnion
  | TokenFilter
  | TokenWhere
  | TokenAnd
  | TokenMax
  | TokenInfer
  | TokenPrint
  | TokenURL String
  | TokenInt Int
  | TokenVar String
  | TokenEQUAL
  | TokenGREATEREQUAL
  | TokenLeftBracket
  | TokenRightBracket
  deriving (Eq, Show)
}