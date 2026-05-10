{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE RecordWildCards #-}

module MCP.Types where

import GHC.Generics (Generic)
import Data.Aeson
import Data.Aeson.Types (Parser)
import Data.Text (Text)
import qualified Data.Text as T
import Data.Map (Map)
import qualified Data.Map as Map
import Data.Vector (Vector)
import qualified Data.Vector as V
import Data.Scientific (Scientific)
import Data.Maybe (catMaybes)

----------------------------------------------------------------------
-- JSON-RPC 2.0 基础类型
----------------------------------------------------------------------

data JsonRpcId = JsonRpcIdText Text
                | JsonRpcIdNumber Scientific
                | JsonRpcIdNull
  deriving (Show, Eq, Ord, Generic)

instance ToJSON JsonRpcId where
  toJSON (JsonRpcIdText t) = String t
  toJSON (JsonRpcIdNumber n) = Number n
  toJSON JsonRpcIdNull = Null

instance FromJSON JsonRpcId where
  parseJSON (String t) = pure $ JsonRpcIdText t
  parseJSON (Number n) = pure $ JsonRpcIdNumber n
  parseJSON Null = pure JsonRpcIdNull
  parseJSON _ = fail "Invalid JsonRpcId"

data JsonRpcRequest = JsonRpcRequest
  { jsonrpc :: Text
  , reqId :: Maybe JsonRpcId
  , method :: Text
  , params :: Maybe Value
  } deriving (Show, Eq, Generic)

instance ToJSON JsonRpcRequest where
  toJSON JsonRpcRequest{..} = object $
    [ "jsonrpc" .= jsonrpc
    , "id" .= reqId
    , "method" .= method
    ] ++ catMaybes
    [ ("params" .=) <$> params
    ]

instance FromJSON JsonRpcRequest where
  parseJSON = withObject "JsonRpcRequest" $ \v -> do
    jsonrpc <- v .: "jsonrpc"
    reqId <- v .:? "id"
    method <- v .: "method"
    params <- v .:? "params"
    pure JsonRpcRequest{..}

data JsonRpcResponse = JsonRpcResponse
  { resJsonrpc :: Text
  , resId :: Maybe JsonRpcId
  , resResult :: Maybe Value
  , resError :: Maybe JsonRpcError
  } deriving (Show, Eq, Generic)

instance ToJSON JsonRpcResponse where
  toJSON JsonRpcResponse{..} = object $
    [ "jsonrpc" .= resJsonrpc
    , "id" .= resId
    ] ++ catMaybes
    [ ("result" .=) <$> resResult
    , ("error" .=) <$> resError
    ]

instance FromJSON JsonRpcResponse where
  parseJSON = withObject "JsonRpcResponse" $ \v -> do
    resJsonrpc <- v .: "jsonrpc"
    resId <- v .:? "id"
    resResult <- v .:? "result"
    resError <- v .:? "error"
    pure JsonRpcResponse{..}

data JsonRpcError = JsonRpcError
  { errCode :: Int
  , errMessage :: Text
  , errData :: Maybe Value
  } deriving (Show, Eq, Generic)

instance ToJSON JsonRpcError where
  toJSON JsonRpcError{..} = object $
    [ "code" .= errCode
    , "message" .= errMessage
    ] ++ catMaybes
    [ ("data" .=) <$> errData
    ]

instance FromJSON JsonRpcError where
  parseJSON = withObject "JsonRpcError" $ \v -> do
    errCode <- v .: "code"
    errMessage <- v .: "message"
    errData <- v .:? "data"
    pure JsonRpcError{..}

data JsonRpcNotification = JsonRpcNotification
  { notifJsonrpc :: Text
  , notifMethod :: Text
  , notifParams :: Maybe Value
  } deriving (Show, Eq, Generic)

instance ToJSON JsonRpcNotification where
  toJSON JsonRpcNotification{..} = object $
    [ "jsonrpc" .= notifJsonrpc
    , "method" .= notifMethod
    ] ++ catMaybes
    [ ("params" .=) <$> notifParams
    ]

instance FromJSON JsonRpcNotification where
  parseJSON = withObject "JsonRpcNotification" $ \v -> do
    notifJsonrpc <- v .: "jsonrpc"
    notifMethod <- v .: "method"
    notifParams <- v .:? "params"
    pure JsonRpcNotification{..}

----------------------------------------------------------------------
-- MCP 协议类型
----------------------------------------------------------------------

data InitializeRequestParams = InitializeRequestParams
  { protocolVersion :: Text
  , capabilities :: ClientCapabilities
  , clientInfo :: Implementation
  } deriving (Show, Eq, Generic)

instance ToJSON InitializeRequestParams where
  toJSON InitializeRequestParams{..} = object
    [ "protocolVersion" .= protocolVersion
    , "capabilities" .= capabilities
    , "clientInfo" .= clientInfo
    ]

instance FromJSON InitializeRequestParams where
  parseJSON = withObject "InitializeRequestParams" $ \v -> do
    protocolVersion <- v .: "protocolVersion"
    capabilities <- v .: "capabilities"
    clientInfo <- v .: "clientInfo"
    pure InitializeRequestParams{..}

data ClientCapabilities = ClientCapabilities
  { capExperimental :: Maybe (Map Text Value)
  , capRoots :: Maybe RootsClientCapabilities
  , capSampling :: Maybe SamplingClientCapabilities
  } deriving (Show, Eq, Generic)

instance ToJSON ClientCapabilities where
  toJSON ClientCapabilities{..} = object $ catMaybes
    [ ("experimental" .=) <$> capExperimental
    , ("roots" .=) <$> capRoots
    , ("sampling" .=) <$> capSampling
    ]

instance FromJSON ClientCapabilities where
  parseJSON = withObject "ClientCapabilities" $ \v -> do
    capExperimental <- v .:? "experimental"
    capRoots <- v .:? "roots"
    capSampling <- v .:? "sampling"
    pure ClientCapabilities{..}

data RootsClientCapabilities = RootsClientCapabilities
  { rootsListChanged :: Bool
  } deriving (Show, Eq, Generic)

instance ToJSON RootsClientCapabilities where
  toJSON RootsClientCapabilities{..} = object
    [ "listChanged" .= rootsListChanged
    ]

instance FromJSON RootsClientCapabilities where
  parseJSON = withObject "RootsClientCapabilities" $ \v -> do
    rootsListChanged <- v .:? "listChanged" .!= False
    pure RootsClientCapabilities{..}

data SamplingClientCapabilities = SamplingClientCapabilities
  deriving (Show, Eq, Generic)

instance ToJSON SamplingClientCapabilities where
  toJSON SamplingClientCapabilities = object []

instance FromJSON SamplingClientCapabilities where
  parseJSON = const $ pure SamplingClientCapabilities

data Implementation = Implementation
  { implName :: Text
  , implVersion :: Text
  } deriving (Show, Eq, Generic)

instance ToJSON Implementation where
  toJSON Implementation{..} = object
    [ "name" .= implName
    , "version" .= implVersion
    ]

instance FromJSON Implementation where
  parseJSON = withObject "Implementation" $ \v -> do
    implName <- v .: "name"
    implVersion <- v .: "version"
    pure Implementation{..}

data InitializeResult = InitializeResult
  { initResProtocolVersion :: Text
  , initResCapabilities :: ServerCapabilities
  , initResServerInfo :: Implementation
  } deriving (Show, Eq, Generic)

instance ToJSON InitializeResult where
  toJSON InitializeResult{..} = object
    [ "protocolVersion" .= initResProtocolVersion
    , "capabilities" .= initResCapabilities
    , "serverInfo" .= initResServerInfo
    ]

instance FromJSON InitializeResult where
  parseJSON = withObject "InitializeResult" $ \v -> do
    initResProtocolVersion <- v .: "protocolVersion"
    initResCapabilities <- v .: "capabilities"
    initResServerInfo <- v .: "serverInfo"
    pure InitializeResult{..}

data ServerCapabilities = ServerCapabilities
  { sCapExperimental :: Maybe (Map Text Value)
  , sCapTools :: Maybe ToolsServerCapabilities
  , sCapResources :: Maybe ResourcesServerCapabilities
  , sCapPrompts :: Maybe PromptsServerCapabilities
  } deriving (Show, Eq, Generic)

instance ToJSON ServerCapabilities where
  toJSON ServerCapabilities{..} = object $ catMaybes
    [ ("experimental" .=) <$> sCapExperimental
    , ("tools" .=) <$> sCapTools
    , ("resources" .=) <$> sCapResources
    , ("prompts" .=) <$> sCapPrompts
    ]

instance FromJSON ServerCapabilities where
  parseJSON = withObject "ServerCapabilities" $ \v -> do
    sCapExperimental <- v .:? "experimental"
    sCapTools <- v .:? "tools"
    sCapResources <- v .:? "resources"
    sCapPrompts <- v .:? "prompts"
    pure ServerCapabilities{..}

data ToolsServerCapabilities = ToolsServerCapabilities
  { toolsListChanged :: Bool
  } deriving (Show, Eq, Generic)

instance ToJSON ToolsServerCapabilities where
  toJSON ToolsServerCapabilities{..} = object $ catMaybes
    [ ("listChanged" .=) <$> Just toolsListChanged
    ]

instance FromJSON ToolsServerCapabilities where
  parseJSON = withObject "ToolsServerCapabilities" $ \v -> do
    toolsListChanged <- v .:? "listChanged" .!= False
    pure ToolsServerCapabilities{..}

data ResourcesServerCapabilities = ResourcesServerCapabilities
  { resourcesSubscribe :: Bool
  , resourcesListChanged :: Bool
  } deriving (Show, Eq, Generic)

instance ToJSON ResourcesServerCapabilities where
  toJSON ResourcesServerCapabilities{..} = object
    [ "subscribe" .= resourcesSubscribe
    , "listChanged" .= resourcesListChanged
    ]

instance FromJSON ResourcesServerCapabilities where
  parseJSON = withObject "ResourcesServerCapabilities" $ \v -> do
    resourcesSubscribe <- v .:? "subscribe" .!= False
    resourcesListChanged <- v .:? "listChanged" .!= False
    pure ResourcesServerCapabilities{..}

data PromptsServerCapabilities = PromptsServerCapabilities
  { promptsListChanged :: Bool
  } deriving (Show, Eq, Generic)

instance ToJSON PromptsServerCapabilities where
  toJSON PromptsServerCapabilities{..} = object
    [ "listChanged" .= promptsListChanged
    ]

instance FromJSON PromptsServerCapabilities where
  parseJSON = withObject "PromptsServerCapabilities" $ \v -> do
    promptsListChanged <- v .:? "listChanged" .!= False
    pure PromptsServerCapabilities{..}

data Tool = Tool
  { toolName :: Text
  , toolDescription :: Maybe Text
  , toolInputSchema :: Value
  } deriving (Show, Eq, Generic)

instance ToJSON Tool where
  toJSON Tool{..} = object $
    [ "name" .= toolName
    , "inputSchema" .= toolInputSchema
    ] ++ catMaybes
    [ ("description" .=) <$> toolDescription
    ]

instance FromJSON Tool where
  parseJSON = withObject "Tool" $ \v -> do
    toolName <- v .: "name"
    toolDescription <- v .:? "description"
    toolInputSchema <- v .: "inputSchema"
    pure Tool{..}

data ListToolsResult = ListToolsResult
  { listToolsTools :: [Tool]
  , listToolsNextCursor :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON ListToolsResult where
  toJSON ListToolsResult{..} = object $
    [ "tools" .= listToolsTools
    ] ++ catMaybes
    [ ("nextCursor" .=) <$> listToolsNextCursor
    ]

instance FromJSON ListToolsResult where
  parseJSON = withObject "ListToolsResult" $ \v -> do
    listToolsTools <- v .: "tools"
    listToolsNextCursor <- v .:? "nextCursor"
    pure ListToolsResult{..}

data CallToolRequestParams = CallToolRequestParams
  { callToolName :: Text
  , callToolArguments :: Maybe (Map Text Value)
  } deriving (Show, Eq, Generic)

instance ToJSON CallToolRequestParams where
  toJSON CallToolRequestParams{..} = object $
    [ "name" .= callToolName
    ] ++ catMaybes
    [ ("arguments" .=) <$> callToolArguments
    ]

instance FromJSON CallToolRequestParams where
  parseJSON = withObject "CallToolRequestParams" $ \v -> do
    callToolName <- v .: "name"
    callToolArguments <- v .:? "arguments"
    pure CallToolRequestParams{..}

data CallToolResult = CallToolResult
  { callToolContent :: [Content]
  , callToolIsError :: Maybe Bool
  } deriving (Show, Eq, Generic)

instance ToJSON CallToolResult where
  toJSON CallToolResult{..} = object $
    [ "content" .= callToolContent
    ] ++ catMaybes
    [ ("isError" .=) <$> callToolIsError
    ]

instance FromJSON CallToolResult where
  parseJSON = withObject "CallToolResult" $ \v -> do
    callToolContent <- v .: "content"
    callToolIsError <- v .:? "isError"
    pure CallToolResult{..}

data Content = TextContent Text
             | ImageContent Text Text
  deriving (Show, Eq, Generic)

instance ToJSON Content where
  toJSON (TextContent t) = object
    [ "type" .= ("text" :: Text)
    , "text" .= t
    ]
  toJSON (ImageContent mime dataUrl) = object
    [ "type" .= ("image" :: Text)
    , "mimeType" .= mime
    , "data" .= dataUrl
    ]

instance FromJSON Content where
  parseJSON = withObject "Content" $ \v -> do
    t <- v .: "type"
    case t of
      "text" -> TextContent <$> v .: "text"
      "image" -> ImageContent <$> v .: "mimeType" <*> v .: "data"
      _ -> fail $ "Unknown content type: " ++ T.unpack t

data Resource = Resource
  { resUri :: Text
  , resName :: Text
  , resDescription :: Maybe Text
  , resMimeType :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON Resource where
  toJSON Resource{..} = object $
    [ "uri" .= resUri
    , "name" .= resName
    ] ++ catMaybes
    [ ("description" .=) <$> resDescription
    , ("mimeType" .=) <$> resMimeType
    ]

instance FromJSON Resource where
  parseJSON = withObject "Resource" $ \v -> do
    resUri <- v .: "uri"
    resName <- v .: "name"
    resDescription <- v .:? "description"
    resMimeType <- v .:? "mimeType"
    pure Resource{..}

data ListResourcesResult = ListResourcesResult
  { listResResources :: [Resource]
  , listResNextCursor :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON ListResourcesResult where
  toJSON ListResourcesResult{..} = object $
    [ "resources" .= listResResources
    ] ++ catMaybes
    [ ("nextCursor" .=) <$> listResNextCursor
    ]

instance FromJSON ListResourcesResult where
  parseJSON = withObject "ListResourcesResult" $ \v -> do
    listResResources <- v .: "resources"
    listResNextCursor <- v .:? "nextCursor"
    pure ListResourcesResult{..}

data Prompt = Prompt
  { promptName :: Text
  , promptDescription :: Maybe Text
  , promptArguments :: [PromptArgument]
  } deriving (Show, Eq, Generic)

instance ToJSON Prompt where
  toJSON Prompt{..} = object $
    [ "name" .= promptName
    , "arguments" .= promptArguments
    ] ++ catMaybes
    [ ("description" .=) <$> promptDescription
    ]

instance FromJSON Prompt where
  parseJSON = withObject "Prompt" $ \v -> do
    promptName <- v .: "name"
    promptDescription <- v .:? "description"
    promptArguments <- v .:? "arguments" .!= []
    pure Prompt{..}

data PromptArgument = PromptArgument
  { paName :: Text
  , paDescription :: Maybe Text
  , paRequired :: Maybe Bool
  } deriving (Show, Eq, Generic)

instance ToJSON PromptArgument where
  toJSON PromptArgument{..} = object $
    [ "name" .= paName
    ] ++ catMaybes
    [ ("description" .=) <$> paDescription
    , ("required" .=) <$> paRequired
    ]

instance FromJSON PromptArgument where
  parseJSON = withObject "PromptArgument" $ \v -> do
    paName <- v .: "name"
    paDescription <- v .:? "description"
    paRequired <- v .:? "required"
    pure PromptArgument{..}

data ListPromptsResult = ListPromptsResult
  { listPromptsPrompts :: [Prompt]
  , listPromptsNextCursor :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON ListPromptsResult where
  toJSON ListPromptsResult{..} = object $
    [ "prompts" .= listPromptsPrompts
    ] ++ catMaybes
    [ ("nextCursor" .=) <$> listPromptsNextCursor
    ]

instance FromJSON ListPromptsResult where
  parseJSON = withObject "ListPromptsResult" $ \v -> do
    listPromptsPrompts <- v .: "prompts"
    listPromptsNextCursor <- v .:? "nextCursor"
    pure ListPromptsResult{..}

data Root = Root
  { rootUri :: Text
  , rootName :: Maybe Text
  } deriving (Show, Eq, Generic)

instance ToJSON Root where
  toJSON Root{..} = object $
    [ "uri" .= rootUri
    ] ++ catMaybes
    [ ("name" .=) <$> rootName
    ]

instance FromJSON Root where
  parseJSON = withObject "Root" $ \v -> do
    rootUri <- v .: "uri"
    rootName <- v .:? "name"
    pure Root{..}

data ListRootsResult = ListRootsResult
  { listRootsRoots :: [Root]
  } deriving (Show, Eq, Generic)

instance ToJSON ListRootsResult where
  toJSON ListRootsResult{..} = object
    [ "roots" .= listRootsRoots
    ]

instance FromJSON ListRootsResult where
  parseJSON = withObject "ListRootsResult" $ \v -> do
    listRootsRoots <- v .: "roots"
    pure ListRootsResult{..}
