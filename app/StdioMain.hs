{-# LANGUAGE OverloadedStrings #-}

module Main where

import MCP.Types
import MCP.Protocol
import MCP.Server
import MCP.ToolRegistry
import MCP.Transport.Http
import ToolX.Registry
import System.Environment (getArgs)

main :: IO ()
main = do
  args <- getArgs
  let port = case args of
               (p:_) -> read p
               [] -> 8080
  let toolRegistry = registerAllTools newToolRegistry
      serverConfig = ServerConfig
        { scServerName = "Haskell MCP Server"
        , scServerVersion = "0.1.0"
        , scToolRegistry = toolRegistry
        }
  server <- createServer serverConfig
  runHttpServer server port
