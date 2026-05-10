{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE ScopedTypeVariables #-}

module MCP.Protocol
  ( ProtocolHandler(..)
  , ProtocolState(..)
  , newProtocolState
  , handleRequest
  , processIncomingMessage
  ) where

import MCP.Types
import MCP.ToolRegistry
import Data.Text (Text)
import qualified Data.Text as T
import Data.Aeson
import Control.Monad.IO.Class (MonadIO, liftIO)
import Control.Monad.Trans.Except

data ProtocolState = ProtocolState
  { psInitialized :: Bool
  , psProtocolVersion :: Text
  , psToolRegistry :: ToolRegistry
  , psServerInfo :: Implementation
  }

data ProtocolHandler = ProtocolHandler
  { phOnResponse :: JsonRpcResponse -> IO ()
  , phOnNotification :: JsonRpcNotification -> IO ()
  , phGetToolRegistry :: IO ToolRegistry
  , phGetServerInfo :: IO Implementation
  }

newProtocolState :: ToolRegistry -> Implementation -> ProtocolState
newProtocolState toolRegistry serverInfo = ProtocolState
  { psInitialized = False
  , psProtocolVersion = "2024-11-05"
  , psToolRegistry = toolRegistry
  , psServerInfo = serverInfo
  }

mkError :: Int -> Text -> Maybe Value -> JsonRpcError
mkError code msg data' = JsonRpcError code msg data'

handleRequest :: MonadIO m => ProtocolState -> JsonRpcRequest -> m (Either JsonRpcError Value)
handleRequest state req = runExceptT $ do
  case method req of
    "initialize" -> handleInitialize state req
    "tools/list" -> handleListTools state req
    "tools/call" -> handleCallTool state req
    _ -> throwE $ mkError (-32601) "Method not found" Nothing

handleInitialize :: MonadIO m => ProtocolState -> JsonRpcRequest -> ExceptT JsonRpcError m Value
handleInitialize state req = do
  case params req of
    Just p -> do
      case fromJSON p of
        Success (_ :: InitializeRequestParams) -> do
          let serverCaps = ServerCapabilities
                { sCapExperimental = Nothing
                , sCapTools = Just $ ToolsServerCapabilities True
                , sCapResources = Nothing
                , sCapPrompts = Nothing
                }
              result = InitializeResult
                { initResProtocolVersion = psProtocolVersion state
                , initResCapabilities = serverCaps
                , initResServerInfo = psServerInfo state
                }
          return $ toJSON result
        Error e -> throwE $ mkError (-32602) (T.pack e) Nothing
    Nothing -> throwE $ mkError (-32602) "Missing params" Nothing

handleListTools :: MonadIO m => ProtocolState -> JsonRpcRequest -> ExceptT JsonRpcError m Value
handleListTools state _ = do
  let tools = listTools (psToolRegistry state)
      result = ListToolsResult tools Nothing
  return $ toJSON result

handleCallTool :: MonadIO m => ProtocolState -> JsonRpcRequest -> ExceptT JsonRpcError m Value
handleCallTool state req = do
  case params req of
    Just p -> do
      case fromJSON p of
        Success callParams -> do
          result <- liftIO $ callTool (psToolRegistry state) callParams
          return $ toJSON result
        Error e -> throwE $ mkError (-32602) (T.pack e) Nothing
    Nothing -> throwE $ mkError (-32602) "Missing params" Nothing

processIncomingMessage :: (MonadIO m)
                       => ProtocolState
                       -> Value
                       -> m (ProtocolState, Maybe JsonRpcResponse)
processIncomingMessage state value = do
  case fromJSON value of
    Success req -> do
      eitherErrOrRes <- handleRequest state req
      let newState = case method req of
            "initialize" -> state { psInitialized = True }
            _ -> state
          response = case eitherErrOrRes of
            Left err -> Just $ JsonRpcResponse
              { resJsonrpc = "2.0"
              , resId = reqId req
              , resResult = Nothing
              , resError = Just err
              }
            Right res -> Just $ JsonRpcResponse
              { resJsonrpc = "2.0"
              , resId = reqId req
              , resResult = Just res
              , resError = Nothing
              }
      return (newState, response)
    Error _ -> do
      case fromJSON value of
        Success (_ :: JsonRpcNotification) -> return (state, Nothing)
        Error _ -> do
          let errResp = JsonRpcResponse
                { resJsonrpc = "2.0"
                , resId = Nothing
                , resResult = Nothing
                , resError = Just $ mkError (-32700) "Parse error" Nothing
                }
          return (state, Just errResp)
