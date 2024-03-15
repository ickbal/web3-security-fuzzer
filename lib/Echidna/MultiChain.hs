module Echidna.MultiChain where

import Data.Map (Map)
import qualified Data.Map as Map
import Data.Text (Text, pack)

-- | Chain configurations for L2 security testing
data ChainConfig = ChainConfig
  { chainId :: Integer
  , name :: Text
  , precompiles :: Map Text Text
  , gasModifiers :: Map Text Integer
  , features :: [ChainFeature]
  } deriving (Show, Eq)

data ChainFeature = EIP1559 | ArbitrumStylus | OptimismBedrock | BaseOptimism
  deriving (Show, Eq)

-- Production chain configurations
productionChains :: Map Text ChainConfig
productionChains = Map.fromList
  [ ("mainnet", ChainConfig 1 "Ethereum Mainnet" Map.empty Map.empty [EIP1559])
  , ("arbitrum", ChainConfig 42161 "Arbitrum One" arbPrecompiles arbGas [ArbitrumStylus, EIP1559])
  , ("optimism", ChainConfig 10 "Optimism Mainnet" optPrecompiles optGas [OptimismBedrock, EIP1559])
  , ("base", ChainConfig 8453 "Base Mainnet" basePrecompiles baseGas [BaseOptimism, EIP1559])
  , ("polygon", ChainConfig 137 "Polygon PoS" polyPrecompiles polyGas [EIP1559])
  ]
  where
    arbPrecompiles = Map.fromList
      [ ("0x64", "ArbSys")
      , ("0x65", "ArbGasInfo")
      , ("0x6b", "ArbRetryableTx")
      ]
    arbGas = Map.fromList [("SSTORE", 20000), ("SLOAD", 100)]
    
    optPrecompiles = Map.fromList
      [ ("0x4200000000000000000000000000000000000006", "WETH9")
      , ("0x4200000000000000000000000000000000000007", "L2CrossDomainMessenger")
      , ("0x4200000000000000000000000000000000000010", "L2StandardBridge")
      ]
    optGas = Map.fromList [("CALL", 2600), ("STATICCALL", 2100), ("DELEGATECALL", 2600)]
    
    basePrecompiles = optPrecompiles
    baseGas = optGas
    
    polyPrecompiles = Map.fromList
      [ ("0x0000000000000000000000000000000000001001", "ValidatorSet")
      , ("0x0000000000000000000000000000000000001005", "StateSender")
      ]
    polyGas = Map.fromList [("SSTORE", 20000)]

-- | Detect chain-specific vulnerabilities
detectChainIssues :: ChainConfig -> [Text] -> [SecurityWarning]
detectChainIssues config opcodes = concatMap (checkVuln config) opcodes

data SecurityWarning = SecurityWarning
  { warningType :: Text
  , severity :: Severity
  , mitigation :: Text
  } deriving (Show, Eq)

data Severity = Critical | High | Medium | Low | Info deriving (Show, Eq, Ord)

checkVuln :: ChainConfig -> Text -> [SecurityWarning]
checkVuln cfg op
  | name cfg == "Arbitrum One" && op == "ARBSYS" =
      [SecurityWarning "L1-L2 Call Mismatch" High "Verify block.number corresponds to L1 block"]
  | name cfg == "Optimism Mainnet" && op == "BLOCKHASH" =
      [SecurityWarning "L2 Blockhash Limit" Medium "blockhash only works for 256 blocks on L2"]
  | otherwise = []

-- | Calculate gas costs specific to chain
calculateChainGas :: ChainConfig -> Text -> Integer -> Integer
calculateChainGas cfg opcode baseCost =
  case Map.lookup opcode (gasModifiers cfg) of
    Just modifier -> baseCost + modifier
    Nothing -> baseCost

-- Development checkpoint: 2024-03-05\n
-- Development checkpoint: 2024-03-10\n
-- Development checkpoint: 2024-03-15\n