# QingYe 个人网站

Vue 3 + Vite + Vue Router + Axios，后端使用 Java 17、Spring Boot、Spring Security、MyBatis-Plus 和 MySQL 8。前台提供首页、作品、博客、文章详情和关于页。管理台支持数据概览、个人信息编辑、作品和文章管理。

## 从旧版升级

先备份已有数据库并停掉旧版本。旧版启动时会重置数据，请勿再用它连接正式库。新版关闭了启动 SQL 初始化，已有三张业务表的数据库可以直接沿用。**已有数据时跳过建表和示例导入。** 如旧密码曾实际使用，请先更换，并为网站创建独立数据库账号。旧提交中仍有原配置。

## 首次建库

仅对空库操作。使用有建库和建表权限的账号，从仓库根目录进入 MySQL 客户端，执行以下命令。

```sql
CREATE DATABASE personal_site DEFAULT CHARACTER SET utf8mb4;
USE personal_site;
SOURCE backend/src/main/resources/schema.sql;
```

可选的初始内容位于 `database/seed.sql`。需要原来的个人资料、3 个作品和 4 篇文章时，从仓库根目录用批处理导入一次，遇到错误时停止。不要使用 `--force`。

```sh
mysql --default-character-set=utf8mb4 -u <建库账号> -p personal_site < database/seed.sql
```

Windows 请在 cmd 中执行导入，替换示例账号及尖括号。若不导入，首次登录后在管理台填写个人信息。根目录下的 `database/schema.sql` 是扩展设计稿，本应用只使用后端脚本的三张表。

## 启动后端

在 IDEA 的运行配置或服务管理器中设置以下环境变量。请勿把密钥写入仓库、前端变量或启动参数。Spring Boot 默认不会自动读取 .env 文件。

| 变量 | 设置方法 |
| --- | --- |
| DB_URL | 例如 `jdbc:mysql://127.0.0.1:3306/personal_site?serverTimezone=Asia/Shanghai` |
| DB_USERNAME | 专用账号，仅授予业务表 SELECT、INSERT、UPDATE、DELETE 权限 |
| DB_PASSWORD | 该账号的独立密码 |
| ADMIN_PASSWORD_HASH | 管理员密码的完整 BCrypt 哈希，成本至少为 10，建议 12 |
| SPRING_PROFILES_ACTIVE | 仅本机 HTTP 调试时设置为 `dev`，正式环境不设置 |

管理员账号固定为 `admin`。在装有 Apache htpasswd 的终端运行 `htpasswd -nBC 12 admin`，按提示输入两次密码。将输出中 `admin:` 后面的完整字符串填入 ADMIN_PASSWORD_HASH，保留所有美元符号。在 Bash 或 PowerShell 中赋值时用单引号，IDEA 环境变量框内直接粘贴值。登录时输入原密码。修改哈希后重启服务即可更换密码并清除原有会话。

在 backend 目录使用 JDK 17 和 Maven 运行 `mvn spring-boot:run`，或在 IDEA 运行 PersonalSiteApplication。默认监听 127.0.0.1:8080。单管理员凭据从环境加载，登录状态保存在服务端会话中，闲置 30 分钟失效。

## 启动前端

在 frontend 目录使用 Node.js 22 和 npm 执行 `npm ci`、`npm run dev`，浏览器访问 [首页](http://localhost:5173) 或 [管理台](http://localhost:5173/admin)。前端通过同源 /api 代理访问后端。

仅演示前台时，可在本机 `frontend/.env.local` 写入 `VITE_DEMO=true` 后重启 Vite。此时前台固定使用演示内容，后台仍需连接真实服务。联调前删除该设置。生产构建不会启用演示数据。

## 生产部署

1. 在 backend 目录运行 `mvn clean package`。测试使用临时 H2 数据库。给服务进程注入上述四个必填变量，确保未启用 dev，再运行 `java -jar target/personal-site-1.0.0.jar`。使用普通系统账号和进程管理器保持服务运行。
2. 在 frontend 目录执行 `npm ci` 和 `npm run build`。将 dist 目录内的文件部署到 /var/www/personal-site。不要将仓库、数据库脚本或后端配置放入静态目录。
3. 在同一台服务器上，将 [Nginx 示例](deploy/nginx.conf) 中的 example.com、证书路径和静态目录替换为实际值。确保 nginx.conf 的 http 块加载 mime.types，并在该块内引入示例文件一次。执行 `nginx -t` 通过后重载。仅对外开放网站的 HTTP 和 HTTPS 端口。
4. 通过 HTTPS 访问 /admin/login。默认 Cookie 要求 HTTPS，前后端使用同一域名。按[验收清单](演示检查清单.md)验证。升级前备份数据库，回滚时也要使用关闭启动初始化的版本。

## 接口约定

公开读取使用 GET /api/profile、/api/projects、/api/articles 和 /api/articles/{id}。详情缺失返回 HTTP 404。管理接口统一位于 /api/admin/ 下，需要管理员会话。GET /api/auth/session 返回登录状态与 CSRF 令牌，登录、退出和管理写操作均携带 X-CSRF-TOKEN。POST /api/auth/login 接收表单字段 username、password，POST /api/auth/logout 注销会话。
