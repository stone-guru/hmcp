#!/usr/bin/env python3
"""
简单的 MCP 客户端测试 - 直接调用 MCP 工具
"""

import json
import requests
import sys

BASE_URL = "http://localhost:8080"

def initialize():
    request = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
            "protocolVersion": "2024-11-05",
            "capabilities": {},
            "clientInfo": {
                "name": "Python Test Client",
                "version": "1.0.0"
            }
        }
    }
    print(f"   发送请求到: {BASE_URL}/mcp")
    print(f"   请求内容: {json.dumps(request)}")

    response = requests.post(BASE_URL + "/mcp", json=request, timeout=10)

    print(f"   响应状态码: {response.status_code}")
    print(f"   响应头: {dict(response.headers)}")
    print(f"   响应内容长度: {len(response.text)} 字符")
    print(f"   响应内容前100字符: {response.text[:100] if response.text else '(空)'}")

    if response.status_code != 200:
        print(f"   错误: HTTP {response.status_code}")
        return None

    try:
        return response.json()
    except Exception as e:
        print(f"   JSON 解析错误: {e}")
        return None

def list_tools():
    request = {
        "jsonrpc": "2.0",
        "id": 2,
        "method": "tools/list",
        "params": {}
    }
    response = requests.post(BASE_URL + "/mcp", json=request, timeout=10)
    return response.json()

def call_tool(name, arguments=None):
    request = {
        "jsonrpc": "2.0",
        "id": 3,
        "method": "tools/call",
        "params": {
            "name": name,
            "arguments": arguments or {}
        }
    }
    response = requests.post(BASE_URL + "/mcp", json=request, timeout=10)
    return response.json()

def main():
    print("="*60)
    print("MCP Time Agent 测试")
    print("="*60)

    print("\n1. 初始化 MCP 连接...")
    init_result = initialize()

    if init_result is None:
        print("   初始化失败!")
        return

    if "result" in init_result:
        print(f"   服务器: {init_result['result']['serverInfo']['name']} v{init_result['result']['serverInfo']['version']}")
    else:
        print(f"   错误: {init_result}")
        return

    print("\n2. 列出可用工具...")
    tools_result = list_tools()
    if "result" in tools_result:
        tools = tools_result['result']['tools']
        print(f"   找到 {len(tools)} 个工具:")
        for tool in tools:
            desc = tool.get('description', '无')
            print(f"   - {tool['name']}: {desc}")
    else:
        print(f"   错误: {tools_result}")
        return

    print("\n3. 测试时间工具...")

    print("\n   get_current_time:")
    time_result = call_tool("get_current_time")
    if "result" in time_result:
        content = time_result["result"]["content"][0]["text"]
        print(f"   当前时间: {content}")
    else:
        print(f"   错误: {time_result}")

    print("\n   get_timezone:")
    tz_result = call_tool("get_timezone")
    if "result" in tz_result:
        content = tz_result["result"]["content"][0]["text"]
        print(f"   系统时区: {content}")
    else:
        print(f"   错误: {tz_result}")

    print("\n4. 测试计算器工具...")

    print("\n   add (5 + 3):")
    add_result = call_tool("add", {"a": 5, "b": 3})
    if "result" in add_result:
        content = add_result["result"]["content"][0]["text"]
        print(f"   结果: {content}")
    else:
        print(f"   错误: {add_result}")

    print("\n   multiply (4 * 7):")
    mul_result = call_tool("multiply", {"a": 4, "b": 7})
    if "result" in mul_result:
        content = mul_result["result"]["content"][0]["text"]
        print(f"   结果: {content}")
    else:
        print(f"   错误: {mul_result}")

    print("\n" + "="*60)
    print("测试完成!")
    print("="*60)

if __name__ == "__main__":
    try:
        main()
    except requests.exceptions.ConnectionError as e:
        print(f"连接错误: {e}")
        print("请确保 MCP Server 正在运行 (stack exec hmcp-http -- 8080)")
        sys.exit(1)
    except Exception as e:
        print(f"错误: {str(e)}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
