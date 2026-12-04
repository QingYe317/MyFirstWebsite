-- =============================================================================
-- 个人网站系统（家乡主题）数据库设计
-- 适用：MySQL 8.0+    库名：personal_site    字符集：utf8mb4
--
-- 统一约定
--   1. 引擎统一 InnoDB，支持事务与外键约束
--   2. 主键统一 id BIGINT UNSIGNED 自增
--   3. 时间戳统一 created_at / updated_at；业务软删除统一 deleted（0 未删 / 1 已删）
--   4. 状态统一 status（1 启用/发布 / 0 禁用/草稿），排序统一 sort_order（越小越靠前）
--   5. profile / project / article 三张表为兼容现有后端，原字段一字不动，仅追加扩展字段
--
-- 表清单（19 张）
--   一、账号与权限   admin、user
--   二、个人主页     profile、project、article、tag、article_tag
--   三、家乡主题     hometown、hometown_news、banner、hometown_food、
--                    hometown_scenic、hometown_celebrity、school、hobby
--   四、互动         message、comment
--   五、系统支撑     file、sys_config
-- =============================================================================


-- =============================================================================
-- 一、账号与权限
-- =============================================================================

-- 1. 管理员信息表：后台登录账号，与前台用户分离
CREATE TABLE IF NOT EXISTS admin (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT       COMMENT '主键',
    username        VARCHAR(50)     NOT NULL                      COMMENT '登录账号',
    password        VARCHAR(100)    NOT NULL                      COMMENT '密码（BCrypt 加密存储）',
    nickname        VARCHAR(50)              DEFAULT NULL         COMMENT '昵称',
    avatar          VARCHAR(255)             DEFAULT NULL         COMMENT '头像地址',
    email           VARCHAR(100)             DEFAULT NULL         COMMENT '邮箱',
    phone           VARCHAR(20)              DEFAULT NULL         COMMENT '手机号',
    role            TINYINT         NOT NULL DEFAULT 2            COMMENT '角色：1 超级管理员，2 普通管理员',
    status          TINYINT         NOT NULL DEFAULT 1            COMMENT '状态：1 启用，0 禁用',
    last_login_time DATETIME                 DEFAULT NULL         COMMENT '最后登录时间',
    last_login_ip   VARCHAR(50)              DEFAULT NULL         COMMENT '最后登录 IP',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted         TINYINT         NOT NULL DEFAULT 0            COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_admin_username (username),
    KEY idx_admin_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '管理员信息表';

-- 2. 用户信息表：前台注册用户（游客留言可不关联）
CREATE TABLE IF NOT EXISTS `user` (
    id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT       COMMENT '主键',
    username        VARCHAR(50)     NOT NULL                      COMMENT '登录账号',
    password        VARCHAR(100)    NOT NULL                      COMMENT '密码（BCrypt 加密存储）',
    nickname        VARCHAR(50)              DEFAULT NULL         COMMENT '昵称',
    avatar          VARCHAR(255)             DEFAULT NULL         COMMENT '头像地址',
    email           VARCHAR(100)             DEFAULT NULL         COMMENT '邮箱',
    phone           VARCHAR(20)              DEFAULT NULL         COMMENT '手机号',
    gender          TINYINT         NOT NULL DEFAULT 0            COMMENT '性别：0 未知，1 男，2 女',
    birthday        DATE                     DEFAULT NULL         COMMENT '生日',
    signature       VARCHAR(255)             DEFAULT NULL         COMMENT '个性签名',
    status          TINYINT         NOT NULL DEFAULT 1            COMMENT '状态：1 正常，0 禁用',
    last_login_time DATETIME                 DEFAULT NULL         COMMENT '最后登录时间',
    last_login_ip   VARCHAR(50)              DEFAULT NULL         COMMENT '最后登录 IP',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    updated_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted         TINYINT         NOT NULL DEFAULT 0            COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_username (username),
    UNIQUE KEY uk_user_email (email),
    KEY idx_user_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '前台用户信息表';


-- =============================================================================
-- 二、个人主页
-- =============================================================================

-- 3. 个人信息表：站点主人的资料（单条记录）
--    原有字段 name/title/avatar/bio/email/github/location/skills 保持不变，下游实体类无需改动
CREATE TABLE IF NOT EXISTS profile (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT           COMMENT '主键',
    name        VARCHAR(50)     NOT NULL                          COMMENT '姓名',
    title       VARCHAR(100)             DEFAULT NULL             COMMENT '头衔/身份',
    avatar      VARCHAR(50)              DEFAULT NULL             COMMENT '头像（emoji）',
    bio         TEXT                     DEFAULT NULL             COMMENT '个人简介',
    email       VARCHAR(100)             DEFAULT NULL             COMMENT '邮箱',
    github      VARCHAR(200)             DEFAULT NULL             COMMENT 'GitHub 主页',
    location    VARCHAR(100)             DEFAULT NULL             COMMENT '所在城市',
    skills      VARCHAR(500)             DEFAULT NULL             COMMENT '技能标签，逗号分隔',
    -- 以下为扩展字段
    nickname    VARCHAR(50)              DEFAULT NULL             COMMENT '昵称',
    avatar_url  VARCHAR(255)             DEFAULT NULL             COMMENT '头像图片地址',
    gender      TINYINT         NOT NULL DEFAULT 0                COMMENT '性别：0 未知，1 男，2 女',
    birthday    DATE                     DEFAULT NULL             COMMENT '生日',
    phone       VARCHAR(20)              DEFAULT NULL             COMMENT '手机号',
    wechat      VARCHAR(50)              DEFAULT NULL             COMMENT '微信号',
    qq          VARCHAR(20)              DEFAULT NULL             COMMENT 'QQ 号',
    signature   VARCHAR(255)             DEFAULT NULL             COMMENT '个性签名',
    website     VARCHAR(255)             DEFAULT NULL             COMMENT '个人主页/博客地址',
    motto       VARCHAR(255)             DEFAULT NULL             COMMENT '座右铭',
    view_count  INT             NOT NULL DEFAULT 0                COMMENT '主页访问量',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT         NOT NULL DEFAULT 0                COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '个人信息表';

-- 4. 作品项目表：课程设计与练手项目
CREATE TABLE IF NOT EXISTS project (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT          COMMENT '主键',
    name         VARCHAR(100)    NOT NULL                         COMMENT '作品名称',
    description  TEXT                    DEFAULT NULL             COMMENT '作品描述',
    tech_stack   VARCHAR(300)            DEFAULT NULL             COMMENT '技术栈，逗号分隔',
    link         VARCHAR(300)            DEFAULT NULL             COMMENT '作品链接',
    sort_order   INT             NOT NULL DEFAULT 0               COMMENT '排序号，越小越靠前',
    -- 以下为扩展字段
    cover_image  VARCHAR(255)            DEFAULT NULL             COMMENT '封面图地址',
    category     VARCHAR(50)             DEFAULT NULL             COMMENT '项目分类：Web/后端/课程设计等',
    is_featured  TINYINT         NOT NULL DEFAULT 0               COMMENT '是否精选：1 是，0 否',
    view_count   INT             NOT NULL DEFAULT 0               COMMENT '浏览量',
    start_date   DATE                    DEFAULT NULL             COMMENT '开始时间',
    end_date     DATE                    DEFAULT NULL             COMMENT '完成时间',
    status       TINYINT         NOT NULL DEFAULT 1               COMMENT '状态：1 展示，0 隐藏',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted      TINYINT         NOT NULL DEFAULT 0               COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_project_status_sort (status, sort_order),
    KEY idx_project_category (category)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '作品项目表';

-- 5. 博客文章表
--    原有字段 title/summary/content/tag/created_at 保持不变；tag 为兼容保留，新逻辑建议用 tag/article_tag
CREATE TABLE IF NOT EXISTS article (
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT         COMMENT '主键',
    title         VARCHAR(200)    NOT NULL                        COMMENT '文章标题',
    summary       VARCHAR(500)            DEFAULT NULL            COMMENT '摘要',
    content       TEXT                    DEFAULT NULL            COMMENT '正文',
    tag           VARCHAR(50)             DEFAULT NULL            COMMENT '标签（兼容保留）',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
    -- 以下为扩展字段
    cover_image   VARCHAR(255)            DEFAULT NULL            COMMENT '封面图地址',
    category      VARCHAR(50)             DEFAULT NULL            COMMENT '文章分类',
    author_id     BIGINT UNSIGNED         DEFAULT NULL            COMMENT '作者（管理员）ID',
    view_count    INT             NOT NULL DEFAULT 0              COMMENT '阅读量',
    like_count    INT             NOT NULL DEFAULT 0              COMMENT '点赞数',
    comment_count INT             NOT NULL DEFAULT 0              COMMENT '评论数',
    is_top        TINYINT         NOT NULL DEFAULT 0              COMMENT '是否置顶：1 是，0 否',
    status        TINYINT         NOT NULL DEFAULT 1              COMMENT '状态：1 已发布，0 草稿',
    updated_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted       TINYINT         NOT NULL DEFAULT 0              COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_article_status_time (status, created_at),
    KEY idx_article_category (category),
    KEY idx_article_top (is_top),
    KEY idx_article_author (author_id),
    CONSTRAINT fk_article_author FOREIGN KEY (author_id) REFERENCES admin (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '博客文章表';

-- 6. 标签表
CREATE TABLE IF NOT EXISTS tag (
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT            COMMENT '主键',
    name       VARCHAR(50)     NOT NULL                           COMMENT '标签名称',
    color      VARCHAR(20)              DEFAULT '#409EFF'         COMMENT '标签颜色',
    sort_order INT             NOT NULL DEFAULT 0                 COMMENT '排序号',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_tag_name (name)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '标签表';

-- 7. 文章-标签关联表：多对多
CREATE TABLE IF NOT EXISTS article_tag (
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT            COMMENT '主键',
    article_id BIGINT UNSIGNED NOT NULL                           COMMENT '文章 ID',
    tag_id     BIGINT UNSIGNED NOT NULL                           COMMENT '标签 ID',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_article_tag (article_id, tag_id),
    KEY idx_article_tag_tag (tag_id),
    CONSTRAINT fk_article_tag_article FOREIGN KEY (article_id) REFERENCES article (id) ON DELETE CASCADE,
    CONSTRAINT fk_article_tag_tag FOREIGN KEY (tag_id) REFERENCES tag (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '文章标签关联表';


-- =============================================================================
-- 三、家乡主题
-- =============================================================================

-- 8. 家乡基本信息表：家乡概览，可支持多条（如多个家乡/地区）
CREATE TABLE IF NOT EXISTS hometown (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT           COMMENT '主键',
    name        VARCHAR(100)    NOT NULL                          COMMENT '家乡名称',
    province    VARCHAR(50)              DEFAULT NULL             COMMENT '省份',
    city        VARCHAR(50)              DEFAULT NULL             COMMENT '城市',
    district    VARCHAR(50)              DEFAULT NULL             COMMENT '区/县',
    cover_image VARCHAR(255)             DEFAULT NULL             COMMENT '封面图地址',
    summary     VARCHAR(500)             DEFAULT NULL             COMMENT '一句话简介',
    description LONGTEXT                 DEFAULT NULL             COMMENT '详细介绍',
    history     LONGTEXT                 DEFAULT NULL             COMMENT '历史沿革',
    culture     LONGTEXT                 DEFAULT NULL             COMMENT '特色文化',
    area        DECIMAL(10, 2)           DEFAULT NULL             COMMENT '面积（平方公里）',
    population  DECIMAL(10, 2)           DEFAULT NULL             COMMENT '人口（万人）',
    zip_code    VARCHAR(10)              DEFAULT NULL             COMMENT '邮政编码',
    longitude   DECIMAL(10, 6)           DEFAULT NULL             COMMENT '经度',
    latitude    DECIMAL(10, 6)           DEFAULT NULL             COMMENT '纬度',
    is_default  TINYINT         NOT NULL DEFAULT 0                COMMENT '是否默认展示：1 是，0 否',
    sort_order  INT             NOT NULL DEFAULT 0                COMMENT '排序号',
    status      TINYINT         NOT NULL DEFAULT 1                COMMENT '状态：1 展示，0 隐藏',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT         NOT NULL DEFAULT 0                COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_hometown_name (name),
    KEY idx_hometown_status_sort (status, sort_order)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '家乡基本信息表';

-- 9. 家乡新闻表
CREATE TABLE IF NOT EXISTS hometown_news (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT          COMMENT '主键',
    hometown_id  BIGINT UNSIGNED         DEFAULT NULL             COMMENT '所属家乡 ID',
    title        VARCHAR(200)    NOT NULL                         COMMENT '新闻标题',
    summary      VARCHAR(500)            DEFAULT NULL             COMMENT '摘要',
    content      LONGTEXT                DEFAULT NULL             COMMENT '正文',
    cover_image  VARCHAR(255)            DEFAULT NULL             COMMENT '封面图地址',
    category     VARCHAR(50)             DEFAULT NULL             COMMENT '新闻分类：时政/民生/文化等',
    author       VARCHAR(50)             DEFAULT NULL             COMMENT '作者',
    source       VARCHAR(100)            DEFAULT NULL             COMMENT '来源',
    view_count   INT             NOT NULL DEFAULT 0               COMMENT '阅读量',
    is_top       TINYINT         NOT NULL DEFAULT 0               COMMENT '是否置顶：1 是，0 否',
    status       TINYINT         NOT NULL DEFAULT 1               COMMENT '状态：1 已发布，0 草稿',
    publish_time DATETIME                DEFAULT NULL             COMMENT '发布时间',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted      TINYINT         NOT NULL DEFAULT 0               COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_news_hometown (hometown_id),
    KEY idx_news_status_time (status, publish_time),
    KEY idx_news_category (category),
    CONSTRAINT fk_news_hometown FOREIGN KEY (hometown_id) REFERENCES hometown (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '家乡新闻表';

-- 10. 首页轮播图信息表
CREATE TABLE IF NOT EXISTS banner (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT           COMMENT '主键',
    title       VARCHAR(100)             DEFAULT NULL             COMMENT '标题',
    image_url   VARCHAR(255)    NOT NULL                          COMMENT '图片地址',
    link_url    VARCHAR(255)             DEFAULT NULL             COMMENT '跳转链接',
    description VARCHAR(255)             DEFAULT NULL             COMMENT '描述文字',
    position    VARCHAR(50)     NOT NULL DEFAULT 'home'           COMMENT '展示位置：home/about 等',
    sort_order  INT             NOT NULL DEFAULT 0                COMMENT '排序号，越小越靠前',
    status      TINYINT         NOT NULL DEFAULT 1                COMMENT '状态：1 启用，0 停用',
    start_time  DATETIME                 DEFAULT NULL             COMMENT '生效开始时间',
    end_time    DATETIME                 DEFAULT NULL             COMMENT '生效结束时间',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_banner_position_sort (position, status, sort_order)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '首页轮播图信息表';

-- 11. 家乡美食信息表
CREATE TABLE IF NOT EXISTS hometown_food (
    id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT        COMMENT '主键',
    hometown_id    BIGINT UNSIGNED         DEFAULT NULL           COMMENT '所属家乡 ID',
    name           VARCHAR(100)    NOT NULL                       COMMENT '美食名称',
    cover_image    VARCHAR(255)             DEFAULT NULL          COMMENT '封面图地址',
    summary        VARCHAR(500)             DEFAULT NULL          COMMENT '一句话简介',
    description    LONGTEXT                 DEFAULT NULL          COMMENT '详细介绍',
    category       VARCHAR(50)              DEFAULT NULL          COMMENT '分类：主食/小吃/甜品等',
    price_range    VARCHAR(50)              DEFAULT NULL          COMMENT '价格区间',
    recommend_shop VARCHAR(200)             DEFAULT NULL          COMMENT '推荐店铺',
    address        VARCHAR(255)             DEFAULT NULL          COMMENT '推荐地址',
    is_recommend   TINYINT         NOT NULL DEFAULT 0             COMMENT '是否推荐：1 是，0 否',
    sort_order     INT             NOT NULL DEFAULT 0             COMMENT '排序号',
    view_count     INT             NOT NULL DEFAULT 0             COMMENT '浏览量',
    status         TINYINT         NOT NULL DEFAULT 1             COMMENT '状态：1 展示，0 隐藏',
    created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted        TINYINT         NOT NULL DEFAULT 0             COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_food_hometown (hometown_id),
    KEY idx_food_status_sort (status, sort_order),
    KEY idx_food_category (category),
    CONSTRAINT fk_food_hometown FOREIGN KEY (hometown_id) REFERENCES hometown (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '家乡美食信息表';

-- 12. 家乡旅游景点信息表
CREATE TABLE IF NOT EXISTS hometown_scenic (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT          COMMENT '主键',
    hometown_id  BIGINT UNSIGNED         DEFAULT NULL             COMMENT '所属家乡 ID',
    name         VARCHAR(100)    NOT NULL                         COMMENT '景点名称',
    cover_image  VARCHAR(255)            DEFAULT NULL             COMMENT '封面图地址',
    summary      VARCHAR(500)            DEFAULT NULL             COMMENT '一句话简介',
    description  LONGTEXT                DEFAULT NULL             COMMENT '详细介绍',
    level        VARCHAR(20)             DEFAULT NULL             COMMENT '景区等级：5A/4A 等',
    address      VARCHAR(255)            DEFAULT NULL             COMMENT '地址',
    ticket_price DECIMAL(8, 2)           DEFAULT NULL             COMMENT '门票价格（元）',
    open_time    VARCHAR(100)            DEFAULT NULL             COMMENT '开放时间',
    phone        VARCHAR(30)             DEFAULT NULL             COMMENT '咨询电话',
    longitude    DECIMAL(10, 6)          DEFAULT NULL             COMMENT '经度',
    latitude     DECIMAL(10, 6)          DEFAULT NULL             COMMENT '纬度',
    is_recommend TINYINT         NOT NULL DEFAULT 0               COMMENT '是否推荐：1 是，0 否',
    sort_order   INT             NOT NULL DEFAULT 0               COMMENT '排序号',
    view_count   INT             NOT NULL DEFAULT 0               COMMENT '浏览量',
    status       TINYINT         NOT NULL DEFAULT 1               COMMENT '状态：1 展示，0 隐藏',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted      TINYINT         NOT NULL DEFAULT 0               COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_scenic_hometown (hometown_id),
    KEY idx_scenic_status_sort (status, sort_order),
    KEY idx_scenic_level (level),
    CONSTRAINT fk_scenic_hometown FOREIGN KEY (hometown_id) REFERENCES hometown (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '家乡旅游景点信息表';

-- 13. 家乡名人信息表
CREATE TABLE IF NOT EXISTS hometown_celebrity (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT          COMMENT '主键',
    hometown_id  BIGINT UNSIGNED         DEFAULT NULL             COMMENT '所属家乡 ID',
    name         VARCHAR(100)    NOT NULL                         COMMENT '名人姓名',
    cover_image  VARCHAR(255)            DEFAULT NULL             COMMENT '照片地址',
    summary      VARCHAR(500)            DEFAULT NULL             COMMENT '一句话简介',
    biography    LONGTEXT                DEFAULT NULL             COMMENT '生平事迹',
    era          VARCHAR(50)             DEFAULT NULL             COMMENT '朝代/年代',
    birth_place  VARCHAR(200)            DEFAULT NULL             COMMENT '出生地',
    achievement  LONGTEXT                DEFAULT NULL             COMMENT '主要成就',
    is_recommend TINYINT         NOT NULL DEFAULT 0               COMMENT '是否推荐：1 是，0 否',
    sort_order   INT             NOT NULL DEFAULT 0               COMMENT '排序号',
    view_count   INT             NOT NULL DEFAULT 0               COMMENT '浏览量',
    status       TINYINT         NOT NULL DEFAULT 1               COMMENT '状态：1 展示，0 隐藏',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted      TINYINT         NOT NULL DEFAULT 0               COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_celebrity_hometown (hometown_id),
    KEY idx_celebrity_status_sort (status, sort_order),
    KEY idx_celebrity_era (era),
    CONSTRAINT fk_celebrity_hometown FOREIGN KEY (hometown_id) REFERENCES hometown (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '家乡名人信息表';

-- 14. 母校信息表：求学经历
CREATE TABLE IF NOT EXISTS school (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT           COMMENT '主键',
    name        VARCHAR(150)    NOT NULL                          COMMENT '学校名称',
    logo        VARCHAR(255)             DEFAULT NULL             COMMENT '校徽/校门图片',
    school_type VARCHAR(50)              DEFAULT NULL             COMMENT '学校类型：小学/初中/高中/大学',
    address     VARCHAR(255)             DEFAULT NULL             COMMENT '学校地址',
    website     VARCHAR(255)             DEFAULT NULL             COMMENT '学校官网',
    start_year  SMALLINT                 DEFAULT NULL             COMMENT '入学年份',
    end_year    SMALLINT                 DEFAULT NULL             COMMENT '毕业年份',
    major       VARCHAR(100)             DEFAULT NULL             COMMENT '专业',
    degree      VARCHAR(50)              DEFAULT NULL             COMMENT '学历/学位',
    description LONGTEXT                 DEFAULT NULL             COMMENT '学校简介/在校经历',
    is_current  TINYINT         NOT NULL DEFAULT 0                COMMENT '是否在读：1 是，0 否',
    sort_order  INT             NOT NULL DEFAULT 0                COMMENT '排序号',
    status      TINYINT         NOT NULL DEFAULT 1                COMMENT '状态：1 展示，0 隐藏',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT         NOT NULL DEFAULT 0                COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_school_type (school_type),
    KEY idx_school_status_sort (status, sort_order)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '母校信息表';

-- 15. 个人兴趣爱好信息表
CREATE TABLE IF NOT EXISTS hobby (
    id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT           COMMENT '主键',
    name        VARCHAR(100)    NOT NULL                          COMMENT '爱好名称',
    icon        VARCHAR(255)             DEFAULT NULL             COMMENT '图标（emoji 或图片地址）',
    cover_image VARCHAR(255)             DEFAULT NULL             COMMENT '封面图地址',
    category    VARCHAR(50)              DEFAULT NULL             COMMENT '分类：运动/音乐/阅读/游戏等',
    description LONGTEXT                 DEFAULT NULL             COMMENT '爱好描述',
    level       TINYINT         NOT NULL DEFAULT 3                COMMENT '熟练度：1-5',
    start_date  DATE                     DEFAULT NULL             COMMENT '开始时间',
    sort_order  INT             NOT NULL DEFAULT 0                COMMENT '排序号',
    status      TINYINT         NOT NULL DEFAULT 1                COMMENT '状态：1 展示，0 隐藏',
    created_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at  DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT         NOT NULL DEFAULT 0                COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_hobby_category (category),
    KEY idx_hobby_status_sort (status, sort_order)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '个人兴趣爱好信息表';


-- =============================================================================
-- 四、互动
-- =============================================================================

-- 16. 留言板表：支持游客留言与楼中楼回复
CREATE TABLE IF NOT EXISTS message (
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT            COMMENT '主键',
    user_id    BIGINT UNSIGNED         DEFAULT NULL               COMMENT '留言用户 ID（游客为空）',
    nickname   VARCHAR(50)             DEFAULT NULL               COMMENT '昵称（游客填写）',
    email      VARCHAR(100)            DEFAULT NULL               COMMENT '邮箱',
    avatar     VARCHAR(255)            DEFAULT NULL               COMMENT '头像地址',
    content    TEXT            NOT NULL                           COMMENT '留言内容',
    parent_id  BIGINT UNSIGNED         DEFAULT NULL               COMMENT '父留言 ID，用于回复',
    ip         VARCHAR(50)             DEFAULT NULL               COMMENT '留言 IP',
    user_agent VARCHAR(255)            DEFAULT NULL               COMMENT '浏览器标识',
    status     TINYINT         NOT NULL DEFAULT 1                 COMMENT '状态：1 正常，0 隐藏',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '留言时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted    TINYINT         NOT NULL DEFAULT 0                 COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_message_user (user_id),
    KEY idx_message_parent (parent_id),
    KEY idx_message_status_time (status, created_at),
    CONSTRAINT fk_message_user FOREIGN KEY (user_id) REFERENCES `user` (id) ON DELETE SET NULL,
    CONSTRAINT fk_message_parent FOREIGN KEY (parent_id) REFERENCES message (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '留言板表';

-- 17. 文章评论表：支持游客评论与楼中楼回复
CREATE TABLE IF NOT EXISTS comment (
    id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT            COMMENT '主键',
    article_id BIGINT UNSIGNED NOT NULL                           COMMENT '文章 ID',
    user_id    BIGINT UNSIGNED         DEFAULT NULL               COMMENT '评论用户 ID（游客为空）',
    nickname   VARCHAR(50)             DEFAULT NULL               COMMENT '昵称（游客填写）',
    email      VARCHAR(100)            DEFAULT NULL               COMMENT '邮箱',
    avatar     VARCHAR(255)            DEFAULT NULL               COMMENT '头像地址',
    content    TEXT            NOT NULL                           COMMENT '评论内容',
    parent_id  BIGINT UNSIGNED         DEFAULT NULL               COMMENT '父评论 ID，用于回复',
    like_count INT             NOT NULL DEFAULT 0                 COMMENT '点赞数',
    status     TINYINT         NOT NULL DEFAULT 1                 COMMENT '状态：1 正常，0 隐藏',
    created_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
    updated_at DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted    TINYINT         NOT NULL DEFAULT 0                 COMMENT '逻辑删除：0 未删除，1 已删除',
    PRIMARY KEY (id),
    KEY idx_comment_article (article_id),
    KEY idx_comment_user (user_id),
    KEY idx_comment_parent (parent_id),
    KEY idx_comment_status_time (status, created_at),
    CONSTRAINT fk_comment_article FOREIGN KEY (article_id) REFERENCES article (id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES `user` (id) ON DELETE SET NULL,
    CONSTRAINT fk_comment_parent FOREIGN KEY (parent_id) REFERENCES comment (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '文章评论表';


-- =============================================================================
-- 五、系统支撑
-- =============================================================================

-- 18. 文件资源表：统一管理上传的图片/附件
CREATE TABLE IF NOT EXISTS file (
    id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT         COMMENT '主键',
    original_name VARCHAR(255)             DEFAULT NULL           COMMENT '原始文件名',
    file_name     VARCHAR(255)    NOT NULL                        COMMENT '存储文件名',
    file_path     VARCHAR(500)    NOT NULL                        COMMENT '存储路径',
    file_url      VARCHAR(500)    NOT NULL                        COMMENT '访问地址',
    file_type     VARCHAR(50)              DEFAULT NULL           COMMENT '文件类型：image/video/doc',
    mime_type     VARCHAR(100)             DEFAULT NULL           COMMENT 'MIME 类型',
    file_size     BIGINT                   DEFAULT NULL           COMMENT '文件大小（字节）',
    module        VARCHAR(50)              DEFAULT NULL           COMMENT '所属模块：banner/food/scenic 等',
    uploader_id   BIGINT UNSIGNED          DEFAULT NULL           COMMENT '上传者（管理员）ID',
    created_at    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
    PRIMARY KEY (id),
    KEY idx_file_module (module),
    KEY idx_file_uploader (uploader_id),
    CONSTRAINT fk_file_uploader FOREIGN KEY (uploader_id) REFERENCES admin (id) ON DELETE SET NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '文件资源表';

-- 19. 系统配置表：站点标题、备案号、联系方式等键值配置
CREATE TABLE IF NOT EXISTS sys_config (
    id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT          COMMENT '主键',
    config_key   VARCHAR(100)    NOT NULL                         COMMENT '配置键',
    config_value TEXT                    DEFAULT NULL             COMMENT '配置值',
    config_name  VARCHAR(100)            DEFAULT NULL             COMMENT '配置名称',
    remark       VARCHAR(255)            DEFAULT NULL             COMMENT '备注说明',
    created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_config_key (config_key)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '系统配置表';
