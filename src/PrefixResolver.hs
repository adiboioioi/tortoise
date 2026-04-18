module PrefixResolver
  ( ResolverState(..)
  , emptyResolver
  , addPrefix
  , setBase
  , resolveURIRef
  , resolveQName
  ) where

import qualified Data.Map.Strict as Map

data ResolverState = ResolverState
  { baseURI  :: Maybe String
  , prefixes :: Map.Map String String
  } deriving (Show)

emptyResolver :: ResolverState
emptyResolver = ResolverState Nothing Map.empty

addPrefix :: String -> String -> ResolverState -> ResolverState
addPrefix name uri st =
  st { prefixes = Map.insert name uri (prefixes st) }

setBase :: String -> ResolverState -> ResolverState
setBase uri st = st { baseURI = Just uri }

resolveURIRef :: ResolverState -> String -> String
resolveURIRef st ref
  | isAbsolute ref = ref
  | otherwise =
      case baseURI st of
        Just b  -> b ++ ref
        Nothing -> ref
  where
    isAbsolute s =
      prefixOf "http://" s || prefixOf "https://" s

resolveQName :: ResolverState -> String -> String -> Either String String
resolveQName st pfx local =
  case Map.lookup pfx (prefixes st) of
    Just uri -> Right (uri ++ local)
    Nothing  -> Left ("Unknown prefix: " ++ pfx)

prefixOf :: String -> String -> Bool
prefixOf pre str = take (length pre) str == pre
