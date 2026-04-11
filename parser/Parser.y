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

%left OR
%left AND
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
    : UNION VAR VAR                 { Union $2 $3 }
    | FILTER VAR WHERE Condition    { Filter $2 $4 }
    | MAX VAR                       { Max $2 }
    | INFER VAR VAR                 { Infer $2 $3 }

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
    | Condition AND Condition       { And $1 $3 }
    | Condition OR  Condition       { Or  $1 $3 }
    | L_Bracket Condition R_Bracket { $2 }

{
parseError :: [Token] -> a
parseError []    = error "Unexpected end of input"
parseError (t:_) = error ("Parse error near token: " ++ show t)

type Var = String

data Statement
  = Load String Var
  | Assign Var Expr
  | Print Var
  deriving Show

data Expr
  = Union Var Var
  | Filter Var Condition
  | Max Var
  | Infer Var Var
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
  | And Condition Condition
  | Or  Condition Condition
  deriving Show
}