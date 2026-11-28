module ParenthesesLess where

import Prelude (($))

(%) :: (a -> b) -> a -> b
(%) = ($)
infixl 1 %
