module Main where

import Parser (lexer, parse)

main :: IO ()
main = getLine >>= print . parse . lexer
