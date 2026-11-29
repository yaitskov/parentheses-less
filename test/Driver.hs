{-# OPTIONS_GHC -Wno-type-defaults #-}
module Driver where

import Control.Exception
import Control.Monad
import Control.Monad.Reader
import Control.Monad.Writer
import Control.Monad.Except
import Control.Monad.Trans.Except
import ParenthesesLess
import Data.Maybe
import Data.List (intercalate)
import Prelude qualified
import Prelude as X hiding (($))

($) :: (a -> b) -> a -> b
($) = (Prelude.$)
infixr 1 $

($$) :: (a -> b) -> a -> b
($$) = (Prelude.$)
infixr 2 $$

($$$) :: (a -> b) -> a -> b
($$$) = (Prelude.$)
infixr 3 $$$

($$$$) :: (a -> b) -> a -> b
($$$$) = (Prelude.$)
infixr 4 $$$$

default (Int)

data Case = forall a. (Show a, Eq a) => Case { got :: a, expected :: a }

instance Show Case where
  show Case {expected, got} = "exp: " <> show expected <> "; got:" <> show got <> ";"

cmp :: (Show a, Eq a) => a -> a -> Maybe Case
cmp a b | a == b = Nothing
        | otherwise = Just $ Case a b
infixr 0 `cmp`

runTests :: [ Maybe Case ] -> IO ()
runTests t
  | null got = pure ()
  | otherwise =
    throwIO . AssertionFailed $ "Failed:\n" <> intercalate "\n" (fmap show got)
  where
    got = catMaybes . fmap sequenceA $ zip [0..] t

go :: (Show a, Eq a) => a -> a -> Maybe Case
go = cmp
infixl 0 `go`

nn :: Monad m => m a -> m b -> m b
nn = (>>)
infixl 2 `nn`

tests :: [Maybe Case]
tests =
  [ pure $ 3 + 2 `cmp` Just 5 -- built-in dollar
  , runReader $$ pure 3 $ 0 `cmp` 3
  , runReader $$ ask $ 1 + 2 `cmp` 3
  , runReader $$ (+4) <$> ask $ 1 + 2 `cmp` 7
  , s3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 10
  , s4 $$$$ 11 `mod` 3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 12
  -- cedilla
  , pure ¸ 3 + 2 `go` Just 5
  , runReader ¸ pure 3 ¸ 0 `go` 3
  , runReader ¸ ask ¸ 1 + 2 `go` 3
  , runReader ¸ (+4) <$> ask ¸ 1 + 2 `go` 7
  , s3 ¸ 8 `div` 3 ¸ 2 * 2 ¸ 2 + 2 `go` 10
  , s3 ¸ 8 `div` 3 + 1 ¸ 2 * 2 ¸ 2 + 2 `go` 11
  , s4 ¸ 11 `mod` 3 ¸ 8 `div` 3 ¸ 2 * 2 ¸ 2 + 2 `go` 12
  --
  , pure % 3 + 2 `go` Just 5
  , runReader % pure 3 % 0 `go` 3
  , runReader % ask % 1 + 2 `go` 3
  , runReader % (+4) <$> ask % 1 + 2 `go` 7
  , s3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 10
  , s3 % 8 `div` 3 + 1 % 2 * 2 % 2 + 2 `go` 11
  , s4 % 11 `mod` 3 % 8 `div` 3 % 2 * 2 % 2 + 2 `go` 12

  , runExcept ¸ when ¸¸ 3 < 4 ¸¸ throwE () `go` Left ()
  , runExcept ¸ when ¸¸ 3 > 4 ¸¸ throwE () `go` Right ()
  , runWriter ¸ tell [True] >> tell [False] `go` ((), [True, False])
  , runReader ¸ runWriterT ¸¸ tell [True] >>> lift ask ¸ 3 `go` (3, [True])
  -- parentheses
  , pure (3 + 2) `go` Just 5
  , runReader (pure 3) 0 `go` 3
  , runReader ask (1 + 2) `go` 3
  , runReader ((+4) <$> ask) 1 + 2 `go` 7
  , s3 (8 `div` 3) (2 * 2) (2 + 2) `go` 10
  , s4 (11 `mod` 3) (8 `div` 3) (2 * 2) (2 + 2) `go` 12
  -- amp doesn't fit
  -- , 3 & 2 & (+) `go` 5
  -- , 2 + 2 & 2 * 2 & 8 `div` 3 & s3 `go` 10
  ]
  where
    s3 a b c = a + b + c
    s4 a b c d = s3 a b c + d

main :: IO ()
main = runTests tests
