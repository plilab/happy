{
module Parser where
}

%name parse
%tokentype { Char }
%error { parseError }

%token
  'a' { 'a' }
  'b' { 'b' }

%%

S :: {Tree ForestId S}
 : [A, >] [A, >]     { NodeS $1 $2 }

A :: {Tree ForestId A}
 : ['a', =] [A, >]   { NodeAa $2 }
 | ['b', >=]         { NodeAb }

{
data Tree a b = NodeS (Tree a A) (Tree a A) | NodeAa (Tree a A) | NodeAb
  deriving Show

data S = S
data A = A

parseError :: [Char] -> a
parseError []      = error "Parse error: unexpected end of input"
parseError (c : _) = error ("Parse error: unexpected character " ++ show c)

lexer :: String -> [[Char]]
lexer input = map (:[]) (go input)
  where
    go [] = []
    go (' ':cs) = go cs
    go ('\t':cs) = go cs
    go ('\n':cs) = go cs
    go (c:cs) = c : go cs
}
