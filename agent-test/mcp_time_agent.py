"""
MCP Time Agent - 使用 langchain 和 MCP 协议查询时间信息
"""

import os
import sys
from typing import List
from langchain_core.messages import HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from langchain.agents import AgentExecutor, create_react_agent
from langchain import hub
from dotenv import load_dotenv

from mcp_client import get_mcp_tools, mcp_client, available_tools

# 加载环境变量
load_dotenv()

# 获取 API key
api_key = os.getenv("OPENAI_API_KEY")
if not api_key:
    print("错误: 请设置 OPENAI_API_KEY 环境变量")
    print("创建 .env 文件并添加: OPENAI_API_KEY=your-api-key-here")
    sys.exit(1)


def main():
    """主函数 - 创建并运行 Agent"""

    # 初始化 LLM
    llm = ChatOpenAI(
        model="gpt-4",
        api_key=api_key,
        temperature=0
    )

    # 获取 MCP 工具
    tools = get_mcp_tools()

    if not tools:
        print("警告: 没有可用的 MCP 工具")
        return

    print(f"已加载 {len(tools)} 个 MCP 工具:")
    for tool in tools:
        print(f"  - {tool.name}: {tool.description}")

    # 从 hub 拉取 ReAct agent prompt
    prompt = hub.pull("hwchase17/react")

    # 创建 ReAct agent
    agent = create_react_agent(llm, tools, prompt)

    # 创建 agent executor
    agent_executor = AgentExecutor(
        agent=agent,
        tools=tools,
        verbose=True,
        max_iterations=5
    )

    # 测试查询
    test_queries = [
        "现在几点了？",
        "当前系统时区是什么？",
        "请告诉我当前的时间和中国时区"
    ]

    print("\n" + "="*60)
    print("MCP Time Agent 测试")
    print("="*60)

    for i, query in enumerate(test_queries, 1):
        print(f"\n测试 {i}: {query}")
        print("-" * 60)

        try:
            result = agent_executor.invoke({"input": query})
            print(f"结果: {result['output']}")
        except Exception as e:
            print(f"错误: {str(e)}")

        print()


def interactive_mode():
    """交互模式"""
    llm = ChatOpenAI(
        model="gpt-4",
        api_key=api_key,
        temperature=0
    )

    tools = get_mcp_tools()

    if not tools:
        print("错误: 没有可用的 MCP 工具")
        return

    prompt = hub.pull("hwchase17/react")
    agent = create_react_agent(llm, tools, prompt)
    agent_executor = AgentExecutor(
        agent=agent,
        tools=tools,
        verbose=True,
        max_iterations=5
    )

    print("\n" + "="*60)
    print("MCP Time Agent - 交互模式")
    print("="*60)
    print("输入你的问题，按 Ctrl+C 退出\n")

    while True:
        try:
            query = input("你: ").strip()
            if not query:
                continue

            if query.lower() in ['quit', 'exit', 'q']:
                print("再见!")
                break

            result = agent_executor.invoke({"input": query})
            print(f"Agent: {result['output']}\n")

        except KeyboardInterrupt:
            print("\n\n再见!")
            break
        except Exception as e:
            print(f"错误: {str(e)}\n")


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--interactive":
        interactive_mode()
    else:
        main()
