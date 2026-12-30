{
module Parser where
}

%name parse
%tokentype { (Char, Int) }
%indent { (Char, Int) } { fst } { snd }
%error { parseError }

%token
  'i' { 'i' }   -- if
  't' { 't' }   -- then
  'e' { 'e' }   -- else
  'x' { 'x' }
  'y' { 'y' }

%%

S : [E, >]                                         { S $1 }

E : ['i', =] [E, >] ['t', =] [E, >] ['e', =] [E, >]  { IfThenElse $2 $4 $6 }
  | ['i', =] [E, >] ['t', =] [E, >]                  { IfThen $2 $4 }
  | ['x', =]                                         { X }
  | ['y', =]                                         { Y }

{
data S = S E
  deriving Show

data E
  = IfThenElse E E E
  | IfThen E E
  | X
  | Y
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
    go col input@(c:cs)
      | isAlpha c =
          let (word, rest) = span isAlpha input
              token = case word of
                "if"   -> 'i'
                "then" -> 't'
                "else" -> 'e'
                "x"    -> 'x'
                "y"    -> 'y'
                _      -> c
          in (token, col) : go (col + length word) rest
    go col (c:cs) = (c, col) : go (col + 1) cs

isAlpha :: Char -> Bool
isAlpha c = ('a' <= c && c <= 'z') || ('A' <= c && c <= 'Z')

}
