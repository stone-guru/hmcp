{-# LANGUAGE OverloadedStrings #-}

module ToolX.Registry
  ( registerAllTools
  ) where

import MCP.ToolRegistry
import ToolX.Time
import ToolX.Calculator

-- 注册所有ToolX工具到MCP工具注册表
registerAllTools :: ToolRegistry -> ToolRegistry
registerAllTools =
  ToolX.Time.registerTools .
  ToolX.Calculator.registerTools
