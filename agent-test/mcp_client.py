"""
MCP Client for connecting to Haskell MCP Server
"""

import json
import requests
from typing import Dict, List, Any, Optional
from langchain.tools import tool


class MCPClient:
    """Client for connecting to MCP Server via HTTP"""

    def __init__(self, base_url: str = "http://localhost:8080"):
        self.base_url = base_url

    def initialize(self, client_name: str = "Python MCP Client"):
        """Initialize connection with MCP Server"""
        request = {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "initialize",
            "params": {
                "protocolVersion": "2024-11-05",
                "capabilities": {},
                "clientInfo": {
                    "name": client_name,
                    "version": "1.0.0"
                }
            }
        }

        response = requests.post(self.base_url, json=request)
        return response.json()

    def list_tools(self):
        """List all available tools from MCP Server"""
        request = {
            "jsonrpc": "2.0",
            "id": 2,
            "method": "tools/list",
            "params": {}
        }

        response = requests.post(self.base_url, json=request)
        result = response.json()

        if "result" in result:
            return result["result"]["tools"]
        return []

    def call_tool(self, tool_name: str, arguments: Optional[Dict] = None):
        """Call a specific tool on MCP Server"""
        request = {
            "jsonrpc": "2.0",
            "id": 3,
            "method": "tools/call",
            "params": {
                "name": tool_name,
                "arguments": arguments or {}
            }
        }

        response = requests.post(self.base_url, json=request)
        result = response.json()

        if "result" in result:
            return result["result"]
        return {"error": "Tool call failed"}


# Global MCP client instance
mcp_client = MCPClient()

# Initialize connection
try:
    init_result = mcp_client.initialize()
    print(f"MCP Server initialized: {init_result}")
    available_tools = mcp_client.list_tools()
    print(f"Available tools: {[t['name'] for t in available_tools]}")
except Exception as e:
    print(f"Warning: MCP Server not available: {e}")
    available_tools = []


@tool
def get_current_time(timezone: Optional[str] = None) -> str:
    """获取当前时间

    Args:
        timezone: 可选的时区，例如 'Asia/Shanghai'

    Returns:
        当前时间的字符串表示
    """
    try:
        result = mcp_client.call_tool("get_current_time", {"timezone": timezone})
        if "content" in result:
            return result["content"][0]["text"]
        return str(result)
    except Exception as e:
        return f"Error calling MCP tool: {str(e)}"


@tool
def get_timezone() -> str:
    """获取当前系统的时区"""
    try:
        result = mcp_client.call_tool("get_timezone")
        if "content" in result:
            return result["content"][0]["text"]
        return str(result)
    except Exception as e:
        return f"Error calling MCP tool: {str(e)}"


@tool
def format_time(timestamp: str, format: str = "%Y-%m-%d %H:%M:%S") -> str:
    """格式化指定的时间戳

    Args:
        timestamp: ISO8601 格式的时间戳
        format: 格式化字符串，例如 '%Y-%m-%d %H:%M:%S'

    Returns:
        格式化后的时间字符串
    """
    try:
        result = mcp_client.call_tool("format_time", {
            "timestamp": timestamp,
            "format": format
        })
        if "content" in result:
            return result["content"][0]["text"]
        return str(result)
    except Exception as e:
        return f"Error calling MCP tool: {str(e)}"


# 获取所有工具列表
def get_mcp_tools():
    """获取所有可用的 MCP 工具"""
    tools = [get_current_time, get_timezone, format_time]
    return tools
