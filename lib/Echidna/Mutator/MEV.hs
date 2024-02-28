module Echidna.Mutator.MEV where

import Data.Text (Text, isInfixOf, toLower)
import qualified Data.Text as T
import System.Random (randomRIO)
import Data.List (nub)

-- | MEV attack patterns to detect and test
data MEVPattern = Sandwich | Frontrun | Backrun | FlashLoan | Liquidation
  deriving (Show, Eq, Enum, Bounded)

-- | All MEV patterns
allMEVPatterns :: [MEVPattern]
allMEVPatterns = [minBound .. maxBound]

-- | Check if code contains MEV-sensitive operations
hasMEVExposure :: Text -> [MEVPattern]
hasMEVExposure code = filter (matchesPattern code) allMEVPatterns
  where
    matchesPattern c Sandwich = any (\p -> p `isInfixOf` toLower c)
      ["swap", "exchange", "trade", "dex"]
    matchesPattern c Frontrun = any (\p -> p `isInfixOf` toLower c)
      ["oracle", "updateprice", "setprice"]
    matchesPattern c Backrun = matchesPattern c Sandwich
    matchesPattern c FlashLoan = any (\p -> p `isInfixOf` toLower c)
      ["flashloan", "flash_loan", "flashborrow"]
    matchesPattern c Liquidation = any (\p -> p `isInfixOf` toLower c)
      ["liquidat", "healthfactor", "collateral"]

-- | Generate MEV test cases
generateMEVCases :: Text -> IO [Text]
generateMEVCases original = do
  let patterns = hasMEVExposure original
  cases <- mapM (generateCase original) patterns
  return $ nub $ concat cases

generateCase :: Text -> MEVPattern -> IO [Text]
generateCase base FlashLoan = return
  [ base
  , T.replace "function" "function flashLoanAttack_" base
  , base <> "\n// Flash loan: borrow -> manipulate -> repay"
  ]
generateCase base Sandwich = do
  num <- randomRIO (1, 1000 :: Int)
  return
    [ base
    , T.replace "swap" ("swap_sandwich_" <> T.pack (show num)) base
    ]
generateCase base _ = return [base]

-- | Score mutation for MEV effectiveness  
scoreMEVMutation :: Text -> Double
scoreMEVMutation code = fromIntegral (length $ hasMEVExposure code) / 5.0

-- Commit marker: 2024-01-25T14:15:00\n
-- Development checkpoint: 2024-02-15\n
-- Development checkpoint: 2024-02-28\n