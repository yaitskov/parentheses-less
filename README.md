# Parentheses agnostic expressions

Built-in
[`$`](https://hackage-content.haskell.org/package/base-4.22.0.0/docs/Prelude.html#v:-36-)
(dollar operator) in Haskell has the lowest priotity possible - 0 and
this requires using parentheses in situations like follows, because
even a custom comparison operator cannot go lower than 0.

```haskell
tests =
  [ pure (3 + 2) == Just 5
  , runReader (pure 3) 0 == 3
  , runReader ask (1 + 2) == 3
  , runReader ((+4) <$> ask) 1 + 2 == 7
  , s3 (8 `div` 3) (2 * 2) (2 + 2) == 10
  , s4 (11 `mod` 3) (8 `div` 3) (2 * 2) (2 + 2) == 12
  ]
```

Flipping associativity of the operator from right to left
helps with reducing parentheses:

```haskell
import ParenthesesLess

go = (==)
infixl 0 go

tests =
  [ s3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 10
  , s3 % 8 `div` 3 + 1 % 2 * 2 % 2 + 2 `go` 11
  , s4 % 11 `mod` 3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 12 
  ]
```

### Unicode comma-like operator

Percent is easy to type, but it mixes with arithmetic expressions it
is coined to separate. A Unicode comma-like symbol, such as cedilla,
offers better visual perception.

```haskell
import ParenthesesLess

go = (==)
infixl 1 go

tests =
  [ s3 ¸ 8 `div` 3 ¸ 2 * 2 ¸ 2 + 2 `go` 10
  , s3 ¸ 8 `div` 3 + 1 ¸ 2 * 2 ¸ 2 + 2 `go` 11
  , s4 ¸ 11 `mod` 3 ¸ 8 `div` 3 ¸ 2 * 2 ¸ 2 + 2 `go` 12
  
  , runExcept ¸ when ¸¸ 3 < 4 ¸¸ throwE () `go` Left ()
  , runExcept ¸ when ¸¸ 3 > 4 ¸¸ throwE () `go` Right ()
  , runWriter ¸ tell [True] >> tell [False] `go` ((), [True, False])
  , runReader ¸ runWriterT ¸¸ tell [True] >>> lift ask ¸ 3 `go` (3, [True])
  
  ]
```

## Development environment

HLS should be available inside the default dev shell.

```shell
$ nix develop
$ cabal build
$ cabal test
```
