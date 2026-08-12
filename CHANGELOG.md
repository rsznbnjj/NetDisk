# Changelog

本项目所有重要变更都记录在此文件。格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循 [语义化版本 SemVer](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### 规划中

- 数据库建表 SQL 脚本随仓库分发
- 补充服务器单元测试 / 协议一致性测试
- 断点续传的完整链路验证与容错

## [0.1.0] - 2026-08-12

### Added

- 初始发布：Qt 局域网网盘系统（Server + Client 双端）
- **服务端**（QtCore 控制台）
  - Winsock TCP 接入层（`TCPServer`），阻塞式收发
  - 业务内核（`TCPKernel`）：注册 / 登录 / 文件列表 / 上传 / 下载 / 分享 / 提取 / 删除
  - MySQL C API 封装（`MysqlUtils`），含心跳保活线程
  - 自定义二进制通信协议（`pack.h`）
- **客户端**（Qt Widgets）
  - 注册 / 登录界面与文件管理主界面
  - TCP 接入层（`TCPClient`）
  - 文件 MD5 计算（`md5/`），支持秒传与断点续传判定
- 上传策略：正常上传 / 秒传（MD5 去重）/ 断点续传 / 重复上传
- 文件分享：随机提取码，凭码提取文件
- 安全加固：MySQL 连接凭据从硬编码提取到 `config.ini`，支持 `MYSQL_HOME` / `QTDIR` 环境变量覆盖构建与运行路径
- 版本管理规范：`VERSION` 单一版本源 + `docs/versioning.md` 发布流程 + `CHANGELOG.md` + `.gitignore`
