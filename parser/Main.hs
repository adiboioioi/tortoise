module Main where
import System.Environment (getArgs)
import Tokens
import Parser (parser)

main = do
    args <- getArgs
    case args of
        [file] -> do
            content <- readFile file
            let tokens = alexScanTokens content
            let ast = parser tokens
            print tokens
            print ast
        _ -> putStrLn "Usage: ./parser <file.rql>"