{
module Main where
}

%name parse
%tokentype { (Char, Int) }
%indent { (Char, Int) } { fst } { snd }
%error { parseError }

%token
  'a' { 'a' }
  'b' { 'b' }

%%

S : [A, >] [A, >]     { S $1 $2 }

A : ['a', =] [A, >]   { Aa $2 }
  | ['b', >=]         { Ab }

{
data S = S A A
  deriving Show

data A = Aa A | Ab
  deriving Show

parseError :: [(Char, Int)] -> a
parseError []      = error "Parse error: unexpected end of input"
parseError (c : _) = error ("Parse error: unexpected character " ++ show c)

lexer :: String -> [(Char, Int)]
lexer = go 0
  where
    go _ [] = []
    go col (' ':cs) = go (col + 1) cs
    go col ('\t':cs) = go (col + 1) cs
    go _ ('\n':cs) = go 0 cs
    go col (c:cs) = (c, col) : go (col + 1) cs

main :: IO ()
main = getLine >>= print . parse . lexer
}
