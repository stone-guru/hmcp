{-# LANGUAGE OverloadedStrings #-}

module ToolX.Time
  ( registerTools
  ) where

import MCP.Types
import MCP.ToolRegistry
import Data.Text (Text)
import qualified Data.Text as T
import Data.Time
import Data.Aeson
import Data.Map (Map)
import qualified Data.Map as Map

registerTools :: ToolRegistry -> ToolRegistry
registerTools =
  registerGetCurrentTimeTool .
  registerGetTimezoneTool .
  registerFormatTimeTool

registerGetCurrentTimeTool :: ToolRegistry -> ToolRegistry
registerGetCurrentTimeTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "get_current_time"
      , toolDescription = Just "获取当前时间"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "timezone" .= object
                  [ "type" .= ("string" :: Text)
                  , "description" .= ("可选时区，例如 'Asia/Shanghai'" :: Text)
                  ]
              ]
          ]
      }
    handler inv = do
      now <- getCurrentTime
      let formattedTime = formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%SZ" now
      return $ CallToolResult
        { callToolContent = [TextContent (T.pack formattedTime)]
        , callToolIsError = Just False
        }

registerGetTimezoneTool :: ToolRegistry -> ToolRegistry
registerGetTimezoneTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "get_timezone"
      , toolDescription = Just "获取当前系统时区"
      , toolInputSchema = object [ "type" .= ("object" :: Text) ]
      }
    handler _ = do
      tz <- getCurrentTimeZone
      let tzName = timeZoneName tz
      return $ CallToolResult
        { callToolContent = [TextContent (T.pack tzName)]
        , callToolIsError = Just False
        }

registerFormatTimeTool :: ToolRegistry -> ToolRegistry
registerFormatTimeTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "format_time"
      , toolDescription = Just "格式化指定时间"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "timestamp" .= object
                  [ "type" .= ("string" :: Text)
                  , "description" .= ("时间戳，ISO8601格式" :: Text)
                  ]
              , "format" .= object
                  [ "type" .= ("string" :: Text)
                  , "description" .= ("格式化字符串，例如 '%Y-%m-%d %H:%M:%S'" :: Text)
                  ]
              ]
          ]
      }
    handler inv = do
      case Map.lookup "timestamp" (tiArguments inv) of
        Just (String ts) -> do
          let fmtStr = case Map.lookup "format" (tiArguments inv) of
                        Just (String f) -> T.unpack f
                        _ -> "%Y-%m-%d %H:%M:%S"
              resultText = T.concat
                [ "Timestamp: ", ts
                , " (Format: ", T.pack fmtStr, ")"
                ]
          return $ CallToolResult
            { callToolContent = [TextContent resultText]
            , callToolIsError = Just False
            }
        _ -> return $ CallToolResult
          { callToolContent = [TextContent "Error: Missing required 'timestamp' parameter"]
          , callToolIsError = Just True
          }
