module Main (main) where

import System.Environment (getArgs)
import Tokens (alexScanTokens)
import Parser (parser)
import Evaluator (runProgram)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [file] -> do
      content <- readFile file
      let tokens = alexScanTokens content
      let ast    = parser tokens
      runProgram ast
    _ -> putStrLn "Usage: stack exec -- rdf-query <file.rql>"