# Haskell MCP (Model Context Protocol) Server

这是一个使用 Haskell 实现的 MCP (Model Context Protocol) 服务器。

## 项目结构

```
hmcp/
├── stack.yaml                 # Stack 配置（LTS-24.39）
├── package.yaml               # Cabal 包配置
├── app/
│   ├── StdioMain.hs           # STDIO 服务器入口
│   └── HttpMain.hs            # HTTP 服务器入口（使用 Servant）
├── src/
│   ├── MCP/
│   │   ├── Types.hs           # MCP 协议核心数据类型
│   │   ├── Protocol.hs        # MCP 协议消息处理
│   │   ├── Server.hs          # 服务器核心
│   │   ├── ToolRegistry.hs    # 工具注册表（接口定义）
│   │   └── Transport/
│   │       ├── Stdio.hs       # STDIO 传输层
│   │       └── Http.hs        # HTTP 传输层
│   ├── ToolX/
│   │   ├── Registry.hs        # ToolX 包工具注册
│   │   ├── Time.hs            # 时间工具实现
│   │   └── Calculator.hs      # 计算器工具实现
│   └── HMCP.hs                # 主模块
└── test/
    └── Spec.hs
```

## 特性

- **协议层**：完整实现 MCP 协议的核心数据类型和 JSON-RPC 2.0 消息处理
- **传输层**：
  - STDIO 传输（通过标准输入输出）
  - HTTP 传输（使用 Servant 框架）
- **工具层**：
  - 独立的 ToolX 包，便于扩展
  - 时间工具（get_current_time, get_timezone, format_time）
  - 计算器工具（add, subtract, multiply, divide）

## 构建和运行

### STDIO 模式

```bash
stack build
stack exec hmcp-stdio
```

### HTTP 模式

```bash
stack build
stack exec hmcp-http -- 8080
```

## 工具列表

### 时间工具

- `get_current_time` - 获取当前时间
- `get_timezone` - 获取系统时区
- `format_time` - 格式化时间

### 计算器工具

- `add` - 加法
- `subtract` - 减法
- `multiply` - 乘法
- `divide` - 除法（除零保护）

## 扩展新工具

要添加新工具，只需在 `ToolX` 包中创建新模块，并实现 `registerTools` 函数，然后在 `ToolX.Registry` 中注册即可。
