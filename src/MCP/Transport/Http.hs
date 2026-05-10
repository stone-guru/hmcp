{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE TypeOperators #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE FlexibleContexts #-}

module MCP.Transport.Http
  ( McpAPI
  , mcpAPI
  , mcpServer
  , mcpApp
  , runHttpServer
  ) where

import MCP.Types
import MCP.Protocol
import qualified MCP.Server as MCP
import Servant hiding (Server)
import Servant.Server (Server)
import Network.Wai
import Network.Wai.Handler.Warp (run)
import Data.Aeson
import Control.Monad.IO.Class (liftIO)
import Control.Concurrent.STM
import qualified Data.Text as T

type McpAPI = "mcp" :> ReqBody '[JSON] Value :> Post '[JSON] Value

mcpAPI :: Proxy McpAPI
mcpAPI = Proxy

mcpServer :: MCP.Server -> Server McpAPI
mcpServer server requestValue = do
  currentState <- liftIO $ readTVarIO (MCP.sProtocolState server)
  (newState, mResponse) <- processIncomingMessage currentState requestValue
  liftIO $ atomically $ writeTVar (MCP.sProtocolState server) newState
  case mResponse of
    Just resp -> return $ toJSON resp
    Nothing -> return $ Null

mcpApp :: MCP.Server -> Application
mcpApp server = serve mcpAPI (mcpServer server)

runHttpServer :: MCP.Server -> Int -> IO ()
runHttpServer server port = do
  putStrLn $ "Starting MCP server on port " ++ show port
  run port (mcpApp server)
