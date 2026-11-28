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

The first attempt was just to bump the priority a bit for the dollar
operator, as there are not much standard operators using priority 1
and therefore such change sould not cause priority collisions.

```haskell
import Dollar1 (($))
import Prelude hiding (($))

go = (==)
infixr 0 cmp

tests =
  [ pure $ 1 + 2 `cmp` Just 3
  , runReader $$ ask $ 1 + 2 `cmp` 3
  , runReader $$ (+4) <$> ask $ 1 + 2 `cmp` 7
  , s3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 10
  , s4 $$$$ 11 `mod` 3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 12
  ]
```

The approach with the prioritized dollar is working but it doesn't
scale to cases with multiple arguments. Additional operators `$$` and
`$$$` and so forth are required.

Changing associativity of the composition operator from right to left
collapses the operator explosion.

So dollar operator with only flipped associativity helps with reducing
parentheses in certain situations:

```haskell
import Dollar1 ((%))
go = (==)
infixl 1 go

tests =
  [ s3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 10
  , s3 % 8 `div` 3 + 1 % 2 * 2 % 2 + 2 `go` 11
  , s4 % 11 `mod` 3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 12
  ]
```

## Development environment

HLS should be available inside the default dev shell.

```shell
$ nix develop
$ cabal build
$ cabal test
```
