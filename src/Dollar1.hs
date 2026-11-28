module Dollar1 where

import Prelude (($))

(%) :: (a -> b) -> a -> b
(%) = ($)
infixl 1 %
