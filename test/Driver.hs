{-# LANGUAGE OverloadedRecordDot #-}
{-# OPTIONS_GHC -Wno-type-defaults #-}
module Driver where

import Control.Exception
import Control.Monad.Reader
import Dollar1
import Data.Maybe
import Data.List (intercalate)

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

tests :: [Maybe Case]
tests =
  [ id $ 3 + 2 `cmp` id 5
  , runReader $$ pure 3 $ 0 `cmp` 3
  , runReader $$ ask $ 1 + 2 `cmp` 3
  , runReader $$ (+4) <$> ask $ 1 + 2 `cmp` 7
  , s3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 10
  , s4 $$$$ 11 `mod` 3 $$$ 8 `div` 3 $$ 2 * 2 $ 2 + 2 `cmp` 12
  ]
  where
    s3 a b c = a + b + c
    s4 a b c d = s3 a b c + d

main :: IO ()
main = runTests tests
