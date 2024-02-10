module Echidna.Dashboard.Report where

import Data.Aeson
import GHC.Generics
import Data.Text (Text)
import qualified Data.Text as T
import Data.Time (UTCTime, getCurrentTime)

-- | Enterprise security report format
data SecurityReport = SecurityReport
  { reportId :: Text
  , generatedAt :: UTCTime
  , targetContract :: Text
  , chain :: Text
  , findings :: [Finding]
  , coverage :: CoverageStats
  , executiveSummary :: Text
  } deriving (Show, Generic)

data Finding = Finding
  { findingId :: Text
  , title :: Text
  , description :: Text
  , severity :: SeverityLevel
  , category :: VulnCategory
  , lineNumbers :: [Int]
  , proofOfConcept :: Text
  , remediation :: Text
  } deriving (Show, Generic)

data SeverityLevel = Critical | High | Medium | Low | Informational
  deriving (Show, Generic, Eq, Ord)

data VulnCategory = 
    Reentrancy | Overflow | AccessControl | OracleManipulation 
  | FlashLoan | GasOptimization | LogicError | Upgradability
  deriving (Show, Generic, Eq)

data CoverageStats = CoverageStats
  { lineCoverage :: Double
  , branchCoverage :: Double
  , functionCoverage :: Double
  , totalTransactions :: Int
  , uniqueCodePaths :: Int
  } deriving (Show, Generic)

instance ToJSON SecurityReport
instance ToJSON Finding
instance ToJSON SeverityLevel
instance ToJSON VulnCategory
instance ToJSON CoverageStats

-- | Generate Markdown for GitHub/GitLab
toMarkdown :: SecurityReport -> Text
toMarkdown rep = T.unlines
  [ "# Security Assessment Report"
  , ""
  , "**Target:** " <> targetContract rep
  , ""
  , "**Chain:** " <> chain rep
  , ""
  , "**Generated:** " <> T.pack (show $ generatedAt rep)
  , ""
  , "## Executive Summary"
  , ""
  , executiveSummary rep
  , ""
  , "## Coverage Metrics"
  , ""
  , "- Line Coverage: " <> T.pack (show $ round $ lineCoverage (coverage rep) * 100) <> "%"
  , "- Branch Coverage: " <> T.pack (show $ round $ branchCoverage (coverage rep) * 100) <> "%"
  , "- Total Transactions: " <> T.pack (show $ totalTransactions $ coverage rep)
  , "- Unique Paths: " <> T.pack (show $ uniqueCodePaths $ coverage rep)
  , ""
  , "## Findings (" <> T.pack (show $ length $ findings rep) <> ")"
  , ""
  ] <> T.unlines (map formatFinding (findings rep))
  where
    formatFinding f = T.unlines
      [ "### " <> findingId f <> ": " <> title f
      , ""
      , "**Severity:** " <> T.pack (show $ severity f)
      , ""
      , "**Category:** " <> T.pack (show $ category f)
      , ""
      , "**Description:**"
      , description f
      , ""
      , "**Lines:** " <> T.pack (show $ lineNumbers f)
      , ""
      , "**Proof of Concept:**"
      , "```solidity"
      , proofOfConcept f
      , "```"
      , ""
      , "**Remediation:**"
      , remediation f
      , ""
      ]

-- | Severity to CVSS mapping  
toCVSS :: SeverityLevel -> Double
toCVSS Critical = 9.0
toCVSS High = 7.5
toCVSS Medium = 5.0
toCVSS Low = 2.5
toCVSS Informational = 0.0

-- Commit marker: 2024-02-10T11:00:00\n
-- Development checkpoint: 2024-02-10\n