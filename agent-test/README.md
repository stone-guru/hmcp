# MCP Agent Test Project

这个项目使用 langchain 构建一个 Agent，可以通过 MCP 协议调用 Haskell MCP Server。

## 功能

- 使用 langchain 构建 ReAct Agent
- 通过 MCP 协议连接 Haskell MCP Server
- 调用时间工具获取当前时间

## 快速开始

### 1. 启动 MCP Server

首先启动 Haskell MCP Server（HTTP 模式）：

```bash
cd /Users/bison/workspace/haskell/hmcp
stack exec hmcp-http -- 8080
```

### 2. 安装依赖

```bash
cd agent-test
pip install -r requirements.txt
```

### 3. 配置环境变量

创建 `.env` 文件：

```bash
export OPENAI_API_KEY=your-api-key-here
```

### 4. 运行 Agent

```bash
python mcp_time_agent.py
```

## 项目结构

- `mcp_client.py` - MCP 协议客户端实现
- `mcp_time_agent.py` - 基于 langchain 的时间查询 Agent
- `requirements.txt` - Python 依赖
- `README.md` - 项目说明
