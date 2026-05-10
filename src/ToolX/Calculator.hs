{-# LANGUAGE OverloadedStrings #-}

module ToolX.Calculator
  ( registerTools
  ) where

import MCP.Types
import MCP.ToolRegistry
import Data.Text (Text)
import qualified Data.Text as T
import Data.Aeson
import Data.Map (Map)
import qualified Data.Map as Map
import Data.Scientific (Scientific)

registerTools :: ToolRegistry -> ToolRegistry
registerTools =
  registerAddTool .
  registerSubtractTool .
  registerMultiplyTool .
  registerDivideTool

registerAddTool :: ToolRegistry -> ToolRegistry
registerAddTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "add"
      , toolDescription = Just "计算两个数的和"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "a" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("第一个数" :: Text)
                  ]
              , "b" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("第二个数" :: Text)
                  ]
              ]
          ]
      }
    handler inv = case (getNumber "a" inv, getNumber "b" inv) of
      (Just a, Just b) -> do
        let result :: Double
            result = toDouble a + toDouble b
        return $ CallToolResult
          { callToolContent = [TextContent (T.pack $ show result)]
          , callToolIsError = Just False
          }
      _ -> return $ CallToolResult
          { callToolContent = [TextContent "Error: Missing or invalid number parameters"]
          , callToolIsError = Just True
          }
    getNumber name inv' = case Map.lookup name (tiArguments inv') of
      Just (Number n) -> Just n
      _ -> Nothing
    toDouble :: Scientific -> Double
    toDouble = fromRational . toRational

registerSubtractTool :: ToolRegistry -> ToolRegistry
registerSubtractTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "subtract"
      , toolDescription = Just "计算两个数的差"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "a" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("被减数" :: Text)
                  ]
              , "b" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("减数" :: Text)
                  ]
              ]
          ]
      }
    handler inv = case (getNumber "a" inv, getNumber "b" inv) of
      (Just a, Just b) -> do
        let result :: Double
            result = toDouble a - toDouble b
        return $ CallToolResult
          { callToolContent = [TextContent (T.pack $ show result)]
          , callToolIsError = Just False
          }
      _ -> return $ CallToolResult
          { callToolContent = [TextContent "Error: Missing or invalid number parameters"]
          , callToolIsError = Just True
          }
    getNumber name inv' = case Map.lookup name (tiArguments inv') of
      Just (Number n) -> Just n
      _ -> Nothing
    toDouble :: Scientific -> Double
    toDouble = fromRational . toRational

registerMultiplyTool :: ToolRegistry -> ToolRegistry
registerMultiplyTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "multiply"
      , toolDescription = Just "计算两个数的积"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "a" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("第一个数" :: Text)
                  ]
              , "b" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("第二个数" :: Text)
                  ]
              ]
          ]
      }
    handler inv = case (getNumber "a" inv, getNumber "b" inv) of
      (Just a, Just b) -> do
        let result :: Double
            result = toDouble a * toDouble b
        return $ CallToolResult
          { callToolContent = [TextContent (T.pack $ show result)]
          , callToolIsError = Just False
          }
      _ -> return $ CallToolResult
          { callToolContent = [TextContent "Error: Missing or invalid number parameters"]
          , callToolIsError = Just True
          }
    getNumber name inv' = case Map.lookup name (tiArguments inv') of
      Just (Number n) -> Just n
      _ -> Nothing
    toDouble :: Scientific -> Double
    toDouble = fromRational . toRational

registerDivideTool :: ToolRegistry -> ToolRegistry
registerDivideTool = registerTool tool handler
  where
    tool = Tool
      { toolName = "divide"
      , toolDescription = Just "计算两个数的商"
      , toolInputSchema = object
          [ "type" .= ("object" :: Text)
          , "properties" .= object
              [ "a" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("被除数" :: Text)
                  ]
              , "b" .= object
                  [ "type" .= ("number" :: Text)
                  , "description" .= ("除数" :: Text)
                  ]
              ]
          ]
      }
    handler inv = case (getNumber "a" inv, getNumber "b" inv) of
      (Just a, Just b) ->
        if toDouble b == 0
        then return $ CallToolResult
          { callToolContent = [TextContent "Error: Division by zero"]
          , callToolIsError = Just True
          }
        else do
          let result :: Double
              result = toDouble a / toDouble b
          return $ CallToolResult
            { callToolContent = [TextContent (T.pack $ show result)]
            , callToolIsError = Just False
            }
      _ -> return $ CallToolResult
          { callToolContent = [TextContent "Error: Missing or invalid number parameters"]
          , callToolIsError = Just True
          }
    getNumber name inv' = case Map.lookup name (tiArguments inv') of
      Just (Number n) -> Just n
      _ -> Nothing
    toDouble :: Scientific -> Double
    toDouble = fromRational . toRational
