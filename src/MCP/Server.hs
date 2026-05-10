{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

module MCP.Server
  ( ServerConfig(..)
  , Server(..)
  , createServer
  ) where

import MCP.Types
import MCP.Protocol
import MCP.ToolRegistry
import Control.Concurrent.STM
import Control.Monad (forever)
import qualified Data.Text as T
import Data.Aeson

data ServerConfig = ServerConfig
  { scServerName :: T.Text
  , scServerVersion :: T.Text
  , scToolRegistry :: ToolRegistry
  }

data Server = Server
  { sConfig :: ServerConfig
  , sProtocolState :: TVar ProtocolState
  }

createServer :: ServerConfig -> IO Server
createServer config = do
  let serverInfo = Implementation
        { implName = scServerName config
        , implVersion = scServerVersion config
        }
      initialState = newProtocolState (scToolRegistry config) serverInfo
  stateVar <- newTVarIO initialState
  return $ Server
    { sConfig = config
    , sProtocolState = stateVar
    }
