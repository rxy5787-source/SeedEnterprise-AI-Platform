# SeedEnterprise-AI-Platform 本地运行手册

## B10 本机验收记录（2026-12-13，Asia/Shanghai）

从项目根目录执行。当前工作分支为 `b10-acceptance`，跟踪 `origin/feature/b0-business-foundation`。保留本机现有 Git 提交。使用现有 JDK 17、Maven、Python、Node.js 和仓库锁定的 pnpm，本轮没有安装依赖或重编 Java。

| 组件 | 实测端口 |
| --- | --- |
| MySQL，当前数据库 `seed_b0_dev` | 43306 |
| Redis | 46379 |
| Ollama 对话与向量实例 | 11434 / 48134 |
| Java / Python 知识库 / 助手 | 48180 / 48181 / 48182 |
| Vue | 45173 |

配置留在现有本地启动环境。数据库密码、管理员密码及令牌通过本地授权配置提供。原启动入口见 [README](README.md)。若应用已经运行，前端登录文件由现有 Vite 热更新，不重新启动服务。

本轮验证过的快进更新命令：

```powershell
git fetch --no-tags origin
git merge --ff-only origin/feature/b0-business-foundation
```

先确认工作区干净且位于 B10 工作分支。若出现分歧，保留本地提交并先查清差异。更新前端后刷新 [登录页](http://127.0.0.1:45173/login)，本库使用预填租户「种业企业」，输入现有账号和密码。租户默认值来自 `VITE_APP_DEFAULT_LOGIN_TENANT`。若数据库或租户改过名，核对当前库中的精确名称，不替换历史数据。

浏览器验收可核对品牌、预填租户、工作台和角色菜单。接口中，正确名称应能解析租户，未知名称返回空值。在本机已核对原服务端口、管理员成功审计、员工登录及越权拒绝。本轮沿用已运行实例，未重新迁移或验收冷启动。详细边界见 [B10 验收记录](docs/business/B10-acceptance.md)。

### 租户改名与登录复验（2026-12-13）

在 `seed_b0_dev` 备份 `system_tenant` 到本地 `runtime/seed_b0_dev-system_tenant-before-rename-*.sql`。核对无名称冲突后，只把租户 ID 1 从「芋道源码」改为「种业企业」。原岗位、角色、账号及业务记录继续引用同一 ID。新建环境的种子 SQL 原已使用新名称。

Vite 在原进程重载 `.env`，Java 未重启。刷新 [45173 登录页](http://127.0.0.1:45173/login) 可看到新租户；换账号时旧密码会清空。生产账号 `b0qaprod` 用原凭据在改名后实测登录通过。管理员在改名前有成功登录审计，改名后原会话可进入用户管理，管理员重新输入密码登录未在本轮验证。
