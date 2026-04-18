module TurtleParser
  ( parseTurtleFile
  , parseTurtleText
  ) where

import Control.Monad (void)
import Data.Char (isAlphaNum)
import qualified Data.Set as Set
import Data.Void
import PrefixResolver
import Text.Megaparsec
import Text.Megaparsec.Char
import qualified Text.Megaparsec.Char.Lexer as L
import Triple

type Parser = Parsec Void String

data RawObject
  = ObjURI String
  | ObjQName String String
  | ObjString String
  | ObjInt Integer
  deriving (Show)

data RawTerm
  = TermURI String
  | TermQName String String
  deriving (Show)

parseTurtleFile :: FilePath -> IO (Either String Graph)
parseTurtleFile fp = do
  txt <- readFile fp
  pure (parseTurtleText txt)

parseTurtleText :: String -> Either String Graph
parseTurtleText input =
  case runParser turtleDoc "input.ttl" input of
    Left err -> Left (errorBundlePretty err)
    Right ts -> Right (Set.fromList ts)

scn :: Parser ()
scn = L.space space1 (L.skipLineComment "#") empty

lexeme :: Parser a -> Parser a
lexeme = L.lexeme scn

symbol :: String -> Parser String
symbol = L.symbol scn

dot :: Parser String
dot = symbol "."

semi :: Parser String
semi = symbol ";"

comma :: Parser String
comma = symbol ","

turtleDoc :: Parser [Triple]
turtleDoc = go emptyResolver []
  where
    go st acc = do
      optional scn
      done <- atEnd
      if done
        then pure acc
        else do
          item <- topItem st
          case item of
            Left st'   -> go st' acc
            Right tris -> go st (acc ++ tris)

topItem :: ResolverState -> Parser (Either ResolverState [Triple])
topItem st =
      try (parsePrefixDecl st)
  <|> try (parseBaseDecl st)
  <|> fmap Right (parseTripleStmt st)

parsePrefixDecl :: ResolverState -> Parser (Either ResolverState [Triple])
parsePrefixDecl st = do
  _ <- symbol "@prefix"
  name <- some (alphaNumChar <|> char '_' <|> char '-')
  _ <- char ':'
  scn
  uri <- angleURI
  _ <- dot
  pure $ Left (addPrefix name uri st)

parseBaseDecl :: ResolverState -> Parser (Either ResolverState [Triple])
parseBaseDecl st = do
  _ <- symbol "@base"
  uri <- angleURI
  _ <- dot
  pure $ Left (setBase uri st)

parseTripleStmt :: ResolverState -> Parser [Triple]
parseTripleStmt st = do
  subj <- parseSubject
  scn
  firstGroup <- parseVerbObjects
  restGroups <- many (try (semi *> parseVerbObjects))
  _ <- optional semi
  _ <- dot
  expandTripleGroups st subj (firstGroup : restGroups)

parseVerbObjects :: Parser (RawTerm, [RawObject])
parseVerbObjects = do
  predt <- parsePredicate
  scn
  obj1 <- parseObject
  objs <- many (try (comma *> parseObject))
  pure (predt, obj1 : objs)

expandTripleGroups :: ResolverState -> RawTerm -> [(RawTerm, [RawObject])] -> Parser [Triple]
expandTripleGroups st subj groups = concat <$> mapM expandOne groups
  where
    expandOne (predt, objs) = do
      s <- either fail pure (resolveSubject st subj)
      p <- either fail pure (resolvePredicate st predt)
      os <- mapM (either fail pure . resolveObject st) objs
      pure [(URI s, URI p, o) | o <- os]

parseSubject :: Parser RawTerm
parseSubject = parseURITerm <|> parseQNameTerm

parsePredicate :: Parser RawTerm
parsePredicate = parseURITerm <|> parseQNameTerm

parseObject :: Parser RawObject
parseObject =
      try parseURIObject
  <|> try parseQNameObject
  <|> try parseStringObject
  <|> parseIntObject

parseURITerm :: Parser RawTerm
parseURITerm = TermURI <$> angleURI

parseQNameTerm :: Parser RawTerm
parseQNameTerm = do
  pfx <- some (alphaNumChar <|> char '_' <|> char '-')
  _ <- char ':'
  local <- some (satisfy isQNameChar)
  optional scn
  pure (TermQName pfx local)

parseURIObject :: Parser RawObject
parseURIObject = ObjURI <$> angleURI

parseQNameObject :: Parser RawObject
parseQNameObject = do
  pfx <- some (alphaNumChar <|> char '_' <|> char '-')
  _ <- char ':'
  local <- some (satisfy isQNameChar)
  optional scn
  pure (ObjQName pfx local)

parseStringObject :: Parser RawObject
parseStringObject = ObjString <$> stringLiteral

parseIntObject :: Parser RawObject
parseIntObject = ObjInt <$> lexeme L.decimal

angleURI :: Parser String
angleURI = lexeme $ do
  _ <- char '<'
  inside <- manyTill (satisfy (/= '>')) (char '>')
  pure inside

stringLiteral :: Parser String
stringLiteral = lexeme $ do
  _ <- char '"'
  s <- manyTill L.charLiteral (char '"')
  pure s

isQNameChar :: Char -> Bool
isQNameChar c = isAlphaNum c || c `elem` ['_', '-', '.']

resolveSubject :: ResolverState -> RawTerm -> Either String String
resolveSubject st (TermURI u)     = Right (resolveURIRef st u)
resolveSubject st (TermQName p l) = resolveQName st p l

resolvePredicate :: ResolverState -> RawTerm -> Either String String
resolvePredicate st (TermURI u)     = Right (resolveURIRef st u)
resolvePredicate st (TermQName p l) = resolveQName st p l

resolveObject :: ResolverState -> RawObject -> Either String Term
resolveObject st (ObjURI u)     = Right (URI (resolveURIRef st u))
resolveObject st (ObjQName p l) = URI <$> resolveQName st p l
resolveObject _  (ObjString s)  = Right (StrLit s)
resolveObject _  (ObjInt i)     = Right (IntLit i)
