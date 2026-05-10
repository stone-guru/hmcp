{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

module MCP.ToolRegistry
  ( ToolRegistry(..)
  , ToolHandler
  , ToolInvocation(..)
  , newToolRegistry
  , registerTool
  , listTools
  , callTool
  ) where

import MCP.Types
import Data.Text (Text)
import qualified Data.Text as T
import Data.Map (Map)
import qualified Data.Map as Map
import Control.Monad.IO.Class (MonadIO, liftIO)
import Data.Aeson (Value(..), object, (.=))
import Data.Maybe (fromMaybe)

-- 工具调用处理函数类型
type ToolHandler = ToolInvocation -> IO CallToolResult

-- 工具调用上下文
data ToolInvocation = ToolInvocation
  { tiToolName :: Text
  , tiArguments :: Map Text Value
  } deriving (Show, Eq)

-- 工具注册表，包含工具的元数据和处理函数
data ToolRegistry = ToolRegistry
  { trTools :: Map Text (Tool, ToolHandler)
  }

-- 创建空的工具注册表
newToolRegistry :: ToolRegistry
newToolRegistry = ToolRegistry
  { trTools = Map.empty
  }

-- 注册一个工具
registerTool :: Tool -> ToolHandler -> ToolRegistry -> ToolRegistry
registerTool tool handler registry = registry
  { trTools = Map.insert (toolName tool) (tool, handler) (trTools registry)
  }

-- 列出所有已注册的工具
listTools :: ToolRegistry -> [Tool]
listTools = map fst . Map.elems . trTools

-- 调用一个工具
callTool :: MonadIO m => ToolRegistry -> CallToolRequestParams -> m CallToolResult
callTool registry params = do
  let toolName = callToolName params
      arguments = fromMaybe Map.empty (callToolArguments params)
  case Map.lookup toolName (trTools registry) of
    Just (_, handler) -> liftIO $ handler $ ToolInvocation toolName arguments
    Nothing -> return $ CallToolResult
      { callToolContent = [TextContent $ "Tool not found: " <> toolName]
      , callToolIsError = Just True
      }
