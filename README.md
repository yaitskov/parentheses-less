# dollar1

## Motivation

Built-in
[`$`](https://hackage-content.haskell.org/package/base-4.22.0.0/docs/Prelude.html#v:-36-)
(dollar operator) in Haskell has the lowest priotity possible - 0 and
this requires using parentheses in situations like follows:

```haskell
go = (==)
infixr 0 go

tests =
  [ id $ 1 + 2  `go` 3
  , runReader $$ ask $ 1 + 2 `cmp` 3
  , runReader $$ (+4) <$> ask $ 1 + 2 `cmp` 7
  , s3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 10
  , s4 $$$$ 11 `mod` 3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 12
  ]
```

## Development environment

HLS should be available inside the default dev shell.

```shell
$ nix develop
$ cabal build
$ cabal test
```
