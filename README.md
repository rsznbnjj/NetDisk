# NetDisk — Qt 局域网网盘系统

<p align="center">
  <img src="https://img.shields.io/badge/language-C%2B%2B17-blue" alt="C++17">
  <img src="https://img.shields.io/badge/framework-Qt%205.15.2-green" alt="Qt 5.15.2">
  <img src="https://img.shields.io/badge/database-MySQL%208.0-orange" alt="MySQL 8.0">
  <img src="https://img.shields.io/badge/version-0.1.0-blue" alt="Version">
  <img src="https://img.shields.io/badge/license-MIT-lightgrey" alt="License">
</p>

基于 **Qt 5.15 / C++17 / Winsock / MySQL** 的局域网网盘（云盘）系统，采用经典的 C/S 架构：**Server** 负责接入与数据持久化，**Client** 提供图形化界面。适合作为 Qt 网络编程、TCP 应用层协议设计与 MySQL 交互的学习项目。

## ✨ 功能特性

- **账号体系**：注册、登录，密码经 MD5 摘要后传输
- **文件上传**：自动判定 **正常上传 / 秒传（MD5 去重）/ 断点续传 / 重复上传** 四种场景
- **文件管理**：文件列表、下载、删除（引用计数，多用户共享同一份文件实体）
- **文件分享**：生成随机提取码，其他用户凭提取码「提取」文件
- **自研二进制协议**：TCP 之上自定义定长结构体报文，`char` 协议头 + 数据体，无第三方依赖

## 🏗 架构

```
┌──────────────┐       TCP / 自定义二进制协议        ┌──────────────┐
│   Client     │ ───────────────────────────────────▶ │    Server    │
│  Qt Widgets  │ ◀─────────────────────────────────── │  Qt Core     │
│  客户端界面    │      Winsock (阻塞式)                 │  接入+业务    │
└──────────────┘                                      └──────┬───────┘
                                                             │ MySQL C API
                                                             ▼
                                                     MySQL 8.0 (disk 库)
```

- **server/**：QtCore 控制台程序。`TCPServer` 负责 socket 监听与收发，`TCPKernel` 作为业务内核处理各协议请求，`MysqlUtils` 封装 MySQL C API（带心跳保活线程）。
- **client/**：Qt Widgets 程序。`login.ui` 注册/登录，`widget.ui` 文件管理主界面；`TCPClient` 负责 socket 通信，`md5/` 实现文件 MD5 计算用于去重。

## 📁 目录结构

```
NetDisk/
├── server/                        # 服务器端
│   ├── NetDiskServer.pro
│   ├── config.ini                 # 数据库连接与存储路径配置（演示凭据！）
│   ├── kernel/                    # 业务内核 + TCP 接入封装
│   ├── server/                    # TCPServer：socket 监听/收发
│   ├── mysql/                     # MySQL C API 封装
│   ├── pack.h                     # 通信协议定义（两端共用）
│   └── start_server.bat|ps1       # 启动脚本
└── client/                        # 客户端
    ├── NetDiskClient.pro
    ├── login.ui / widget.ui       # 界面
    ├── kernel/                    # 业务内核
    ├── Client/                    # TCPClient：socket 通信
    ├── md5/                       # MD5 计算
    ├── pack.h                     # 通信协议定义（与 server 保持一致）
    └── img.qrc                    # 图标资源
```

## 🔧 环境依赖

| 组件 | 版本 |
|---|---|
| Qt | 5.15.2（MinGW 64-bit） |
| MySQL | 8.0（含 C API 头文件与 libmysql.dll） |
| 编译器 | MinGW 64-bit（随 Qt 安装） |

### MySQL SDK 路径

Server 编译依赖 MySQL SDK，二选一配置：

1. **推荐**：设置环境变量 `MYSQL_HOME` 指向 MySQL 安装根目录（如 `D:\SQL\mysql-8.0.26-winx64\mysql-8.0.26-winx64`）。
2. 或直接修改 `server/mysql/mysql.pri` 与 `server/NetDiskServer.pro` 中的默认路径（`MYSQL_HOME` 未设置时的回退值）。

## 🛠 构建

用 **Qt Creator** 分别打开 `server/NetDiskServer.pro` 与 `client/NetDiskClient.pro` 构建即可；或命令行：

```bash
cd server && qmake NetDiskServer.pro && mingw32-make     # 服务端
cd client && qmake NetDiskClient.pro && mingw32-make     # 客户端
```

> Server 构建完成后会自动把 `libmysql.dll` 复制到 exe 旁，运行时无需额外配置 DLL 路径。

## ▶ 运行

### 1. 准备数据库

服务器假定存在 `disk` 库及以下表/视图（字段参考源码中的 SQL 语句）：

```sql
CREATE DATABASE disk DEFAULT CHARSET utf8mb4;
USE disk;

CREATE TABLE user (u_id BIGINT AUTO_INCREMENT PRIMARY KEY,
                   u_name VARCHAR(45), u_password VARCHAR(45), u_tel BIGINT);
CREATE TABLE file (f_id BIGINT AUTO_INCREMENT PRIMARY KEY,
                   f_name VARCHAR(45), f_size BIGINT, f_uploadtime VARCHAR(45),
                   f_path VARCHAR(300), f_md5 VARCHAR(45),
                   f_count INT DEFAULT 1, f_finish INT DEFAULT 0);
CREATE TABLE user_file (u_id BIGINT, f_id BIGINT);
CREATE TABLE shared_file (u_id BIGINT, f_id BIGINT, code VARCHAR(9), sharedtime VARCHAR(45));

-- 业务层大量使用视图 myview，需按实际联表逻辑创建（用户文件列表 / 完整性 / 引用计数）
```

### 2. 配置并启动 Server

编辑 `server/config.ini`（默认连接 `127.0.0.1 / root / 123456 / disk`），然后：

```bash
cd server && start_server.bat        # 或 start_server.ps1
```

脚本会自动结束旧进程、设置 Qt 运行环境（`QTDIR`，未设置时回退默认路径）并启动服务，监听 `127.0.0.1:8899`。

### 3. 启动 Client

在 Qt Creator 中运行 `client/NetDiskClient.pro`，或直接运行构建出的客户端 exe。登录/注册即可使用网盘功能。

## 📡 协议一览

定义于 `server/pack.h`（两端保持一致），协议头为 `char m_type`，数据体为定长结构体：

| m_type | 报文 | 说明 |
|---|---|---|
| 1 / 2 | STRU_REG_RQ / STRU_REG_RS | 注册请求 / 回复 |
| 3 / 4 | STRU_LOGIN_RQ / STRU_LOGIN_RS | 登录请求 / 回复 |
| 5 / 6 | STRU_GETFILELIST_RQ / STRU_GETFILELIST_RS | 文件列表请求 / 回复 |
| 7 / 8 | STRU_UPLOADFILEINFO_RQ / STRU_UPLOADFILEINFO_RS | 上传文件信息（判定秒传/断点续传） |
| 9 | STRU_UPLOADFILESTREAM_RQ | 上传文件流（4KB 分块） |
| 10 / 11 | STRU_DOWNLOADFILE_RQ / STRU_DOWNLOADFILE_RS | 下载请求 / 回复（流式） |
| 12 / 13 | STRU_SHAREDFILE_RQ / STRU_SHAREDFILE_RS | 分享请求 / 回复（提取码） |
| 14 / 15 | STRU_IMPORTFILE_RQ / STRU_IMPORTFILE_RS | 凭提取码提取文件 |
| 16 | STRU_DELETEFILE_RQ | 删除文件 |

## ⚠️ 安全说明

> `server/config.ini` 内置**演示用**数据库凭据（`root / 123456`），仅用于本地学习环境。部署到真实环境前**务必修改密码**，并合理配置防火墙、用户权限与存储目录权限。

## 📄 License

本项目以 [MIT](LICENSE) 协议开源。
