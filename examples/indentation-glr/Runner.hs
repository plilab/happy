module Main where

import qualified Data.Map as Map
import Parser (ForestId, GLRResult(..), decode, parse)
import ParserData (S, Tree, lexer)

main :: IO ()
main = getLine >>= printResult . parse . lexer

printResult :: GLRResult -> IO ()
printResult (ParseOK root forest) =
  print (decode (\node -> Map.findWithDefault [] node forest) root :: [Tree ForestId S])
printResult (ParseError tokens _) = putStrLn ("Parse error: " ++ show tokens)
printResult (ParseEOF _) = putStrLn "Premature end of input"
