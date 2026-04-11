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
    MAX         { TokenMax }
    INFER       { TokenInfer }
    PRINT       { TokenPrint }
    URL         { TokenURL $$ }
    INT         { TokenInt $$ }
    VAR         { TokenVar $$ }
    EQUAL       { TokenEQUAL }
    GREATEREQ   { TokenGREATEREQUAL }
    L_Bracket   { TokenLeftBracket }
    R_Bracket   { TokenRightBracket }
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

Condition :: { Condition }
    : URL GREATEREQ INT             { Ge $1 $3 }
    | URL EQUAL URL                 { Eq $1 $3 }
    | Condition AND Condition       { And $1 $3 }
    | L_Bracket Condition R_Bracket { $2 }

{
parseError :: [Token] -> a
parseError [] = error "Unexpected input"
parseError _ = error "Parse error"

type URL = String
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

data Condition
  = Ge URL Int
  | Eq URL URL
  | And Condition Condition
  deriving Show
}