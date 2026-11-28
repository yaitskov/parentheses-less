module Dollar1
  ( module Dollar1
  , module X
  ) where

import Prelude qualified
import Prelude as X hiding (($))

($) :: (a -> b) -> a -> b
($) = (Prelude.$)
infixr 1 $

(%) :: (a -> b) -> a -> b
(%) = (Prelude.$)
infixl 1 %

($$) :: (a -> b) -> a -> b
($$) = (Prelude.$)
infixr 2 $$

($$$) :: (a -> b) -> a -> b
($$$) = (Prelude.$)
infixr 3 $$$

($$$$) :: (a -> b) -> a -> b
($$$$) = (Prelude.$)
infixr 4 $$$$