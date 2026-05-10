{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

module MCP.Transport.Stdio
  ( runStdioServer
  ) where

import MCP.Types
import MCP.Protocol
import MCP.Server
import MCP.ToolRegistry
import Control.Concurrent.STM
import Control.Monad (forever)
import qualified Data.Text as T
import qualified Data.Text.IO as T
import Data.ByteString.Lazy.Char8 (pack, unpack)
import Data.Aeson
import System.IO

-- 运行STDIO模式服务器
runStdioServer :: Server -> IO ()
runStdioServer server = do
  hSetBuffering stdin LineBuffering
  hSetBuffering stdout LineBuffering
  hSetBuffering stderr LineBuffering
  hPutStrLn stderr "Starting MCP server (stdio mode)..."
  forever $ do
    line <- T.hGetLine stdin
    case eitherDecode (pack $ T.unpack line) of
      Right v -> do
        currentState <- readTVarIO (sProtocolState server)
        (newState, mResponse) <- processIncomingMessage currentState v
        atomically $ writeTVar (sProtocolState server) newState
        case mResponse of
          Just resp -> T.hPutStrLn stdout (T.pack $ unpack $ encode resp)
          Nothing -> return ()
      Left err -> hPutStrLn stderr $ "Parse error: " ++ err
