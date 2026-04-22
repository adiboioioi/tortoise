{
module Parser where
import Tokens
}

%name parser
%tokentype { Token }
%error { parseError }

%token
    LOAD        { TokenLoad }
    AS          { TokenAs }
    UNION       { TokenUnion }
    FILTER      { TokenFilter }
    WHERE       { TokenWhere }
    AND         { TokenAnd }
    OR          { TokenOr }
    MAX         { TokenMax }
    INFER       { TokenInfer }
    PRINT       { TokenPrint }
    SUBJECT     { TokenSubject }
    PREDICATE   { TokenPredicate }
    OBJECT      { TokenObject }
    URL         { TokenURL $$ }
    STR         { TokenStr $$ }
    INT         { TokenInt $$ }
    VAR         { TokenVar $$ }
    EQUAL       { TokenEQUAL }
    GREATEREQ   { TokenGREATEREQUAL }
    L_Bracket   { TokenLeftBracket }
    R_Bracket   { TokenRightBracket }
    INTERSECT   { TokenIntersect }
    DIFFERENCE  { TokenDifference }
    NOT         { TokenNot }
    GROUPBY     { TokenGroupBy }
    USING       { TokenUsing }
    LESS        { TokenLESS }
    LESSEQ      { TokenLESSEQ }
    GREATER     { TokenGREATER }
    NOTEQ       { TokenNOTEQ }

%left OR
%left AND
%right NOT
%%

Program :: { [Statement] }
    : StatementList                 { $1 }

StatementList :: { [Statement] }
    : Statement                     { [$1] }
    | Statement StatementList       { $1 : $2 }

Statement :: { Statement }
    : LOAD VAR AS VAR               { Load $2 $4 }
    | VAR EQUAL Expression          { Assign $1 $3 }
    | PRINT VAR                     { Print $2 }

Expression :: { Expr }
    : UNION VAR VAR                         { Union $2 $3 }
    | INTERSECT VAR VAR                     { Intersect $2 $3 }
    | DIFFERENCE VAR VAR                    { Difference $2 $3 }
    | FILTER VAR WHERE Condition            { Filter $2 $4 }
    | MAX VAR                               { Max $2 }
    | MAX VAR WHERE Condition GROUPBY Field { MaxWhere $2 $4 $6 }
    | INFER VAR VAR                         { Infer $2 $3 }
    | INFER VAR VAR USING URL URL           { InferUsing $2 $3 $5 $6 }

Field :: { Field }
    : SUBJECT                       { FSubject }
    | PREDICATE                     { FPredicate }
    | OBJECT                        { FObject }

Value :: { Value }
    : URL                           { VURI $1 }
    | INT                           { VInt $1 }
    | STR                           { VStr $1 }

Condition :: { Condition }
    : Field EQUAL Value             { Eq $1 $3 }
    | Field GREATEREQ INT           { Ge $1 $3 }
    | Field GREATER INT             { Gt $1 $3 }
    | Field LESSEQ INT              { Le $1 $3 }
    | Field LESS INT                { Lt $1 $3 }
    | Field NOTEQ Value             { Neq $1 $3 }
    | NOT Condition                 { Not $2 }
    | Condition AND Condition       { And $1 $3 }
    | Condition OR  Condition       { Or  $1 $3 }
    | L_Bracket Condition R_Bracket { $2 }

{

parseError :: [Token] -> a
parseError [] = error "Parse error: unexpected end of input"
parseError ts = error ("Parse error near: " ++ showTokens (take 3 ts))

showTokens :: [Token] -> String
showTokens = unwords . map showToken

showToken :: Token -> String
showToken TokenLoad = "LOAD"
showToken TokenAs = "AS"
showToken TokenUnion = "UNION"
showToken TokenIntersect = "INTERSECT"
showToken TokenDifference = "DIFFERENCE"
showToken TokenFilter = "FILTER"
showToken TokenWhere = "WHERE"
showToken TokenAnd = "AND"
showToken TokenOr = "OR"
showToken TokenNot = "NOT"
showToken TokenMax = "MAX"
showToken TokenGroupBy = "GROUPBY"
showToken TokenInfer = "INFER"
showToken TokenUsing = "USING"
showToken TokenPrint = "PRINT"
showToken TokenSubject = "SUBJECT"
showToken TokenPredicate = "PREDICATE"
showToken TokenObject = "OBJECT"
showToken (TokenURL u) = "<" ++ u ++ ">"
showToken (TokenStr s) = "\"" ++ s ++ "\""
showToken (TokenInt n) = show n
showToken (TokenVar v) = v
showToken TokenEQUAL = "="
showToken TokenGREATEREQUAL = ">="
showToken TokenLeftBracket = "("
showToken TokenRightBracket = ")"
showToken TokenLESS = "LT"
showToken TokenLESSEQ = "LTE"
showToken TokenGREATER = "GT"
showToken TokenNOTEQ = "NEQ"

type Var = String

data Statement
  = Load String Var
  | Assign Var Expr
  | Print Var
  deriving Show

data Expr
  = Union Var Var
  | Intersect Var Var
  | Difference Var Var
  | Filter Var Condition
  | Max Var
  | MaxWhere Var Condition Field
  | Infer Var Var
  | InferUsing Var Var String String
  deriving Show

data Field
  = FSubject
  | FPredicate
  | FObject
  deriving Show

data Value
  = VURI String
  | VInt Int
  | VStr String
  deriving Show

data Condition
  = Eq  Field Value
  | Ge  Field Int
  | Gt  Field Int
  | Le  Field Int
  | Lt  Field Int
  | Neq Field Value
  | Not Condition
  | And Condition Condition
  | Or  Condition Condition
  deriving Show
}