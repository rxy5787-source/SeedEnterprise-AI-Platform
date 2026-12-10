-- MIT upstream structure export; demo rows omitted.
/*
 Yudao Database Transfer Tool

 Source Server Type    : MySQL

 Target Server Type    : Oracle

 Date: 2026-12-05 06:27:12
*/


-- ----------------------------
-- Table structure for infra_api_access_log
-- ----------------------------
CREATE TABLE infra_api_access_log (
    id number  NOT NULL,
    trace_id varchar2(64 char) DEFAULT '' NULL,
    user_id number DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    application_name varchar2(50 char)  NULL,
    request_method varchar2(16 char) DEFAULT '' NULL,
    request_url varchar2(255 char) DEFAULT '' NULL,
    request_params clob  NULL,
    response_body clob  NULL,
    user_ip varchar2(50 char)  NULL,
    user_agent varchar2(512 char)  NULL,
    operate_module varchar2(50 char) DEFAULT NULL NULL,
    operate_name varchar2(50 char) DEFAULT NULL NULL,
    operate_type smallint DEFAULT 0 NULL,
    begin_time date  NOT NULL,
    end_time date  NOT NULL,
    duration number  NOT NULL,
    result_code number DEFAULT 0 NOT NULL,
    result_msg varchar2(512 char) DEFAULT '' NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE infra_api_access_log ADD CONSTRAINT pk_infra_api_access_log PRIMARY KEY (id);

CREATE INDEX idx_infra_api_access_log_01 ON infra_api_access_log (create_time);

COMMENT ON COLUMN infra_api_access_log.id IS '日志主键';
COMMENT ON COLUMN infra_api_access_log.trace_id IS '链路追踪编号';
COMMENT ON COLUMN infra_api_access_log.user_id IS '用户编号';
COMMENT ON COLUMN infra_api_access_log.user_type IS '用户类型';
COMMENT ON COLUMN infra_api_access_log.application_name IS '应用名';
COMMENT ON COLUMN infra_api_access_log.request_method IS '请求方法名';
COMMENT ON COLUMN infra_api_access_log.request_url IS '请求地址';
COMMENT ON COLUMN infra_api_access_log.request_params IS '请求参数';
COMMENT ON COLUMN infra_api_access_log.response_body IS '响应结果';
COMMENT ON COLUMN infra_api_access_log.user_ip IS '用户 IP';
COMMENT ON COLUMN infra_api_access_log.user_agent IS '浏览器 UA';
COMMENT ON COLUMN infra_api_access_log.operate_module IS '操作模块';
COMMENT ON COLUMN infra_api_access_log.operate_name IS '操作名';
COMMENT ON COLUMN infra_api_access_log.operate_type IS '操作分类';
COMMENT ON COLUMN infra_api_access_log.begin_time IS '开始请求时间';
COMMENT ON COLUMN infra_api_access_log.end_time IS '结束请求时间';
COMMENT ON COLUMN infra_api_access_log.duration IS '执行时长';
COMMENT ON COLUMN infra_api_access_log.result_code IS '结果码';
COMMENT ON COLUMN infra_api_access_log.result_msg IS '结果提示';
COMMENT ON COLUMN infra_api_access_log.creator IS '创建者';
COMMENT ON COLUMN infra_api_access_log.create_time IS '创建时间';
COMMENT ON COLUMN infra_api_access_log.updater IS '更新者';
COMMENT ON COLUMN infra_api_access_log.update_time IS '更新时间';
COMMENT ON COLUMN infra_api_access_log.deleted IS '是否删除';
COMMENT ON COLUMN infra_api_access_log.tenant_id IS '租户编号';
COMMENT ON TABLE infra_api_access_log IS 'API 访问日志表';

CREATE SEQUENCE infra_api_access_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_api_error_log
-- ----------------------------
CREATE TABLE infra_api_error_log (
    id number  NOT NULL,
    trace_id varchar2(64 char)  NULL,
    user_id number DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    application_name varchar2(50 char)  NULL,
    request_method varchar2(16 char)  NULL,
    request_url varchar2(255 char)  NULL,
    request_params clob  NULL,
    user_ip varchar2(50 char)  NULL,
    user_agent varchar2(512 char)  NULL,
    exception_time date  NOT NULL,
    exception_name varchar2(128 char) DEFAULT '' NULL,
    exception_message clob  NULL,
    exception_root_cause_message clob  NULL,
    exception_stack_trace clob  NULL,
    exception_class_name varchar2(512 char)  NULL,
    exception_file_name varchar2(512 char)  NULL,
    exception_method_name varchar2(512 char)  NULL,
    exception_line_number number  NOT NULL,
    process_status smallint  NOT NULL,
    process_time date DEFAULT NULL NULL,
    process_user_id number DEFAULT 0 NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE infra_api_error_log ADD CONSTRAINT pk_infra_api_error_log PRIMARY KEY (id);

CREATE INDEX idx_infra_api_error_log_01 ON infra_api_error_log (create_time);

COMMENT ON COLUMN infra_api_error_log.id IS '编号';
COMMENT ON COLUMN infra_api_error_log.trace_id IS '链路追踪编号';
COMMENT ON COLUMN infra_api_error_log.user_id IS '用户编号';
COMMENT ON COLUMN infra_api_error_log.user_type IS '用户类型';
COMMENT ON COLUMN infra_api_error_log.application_name IS '应用名';
COMMENT ON COLUMN infra_api_error_log.request_method IS '请求方法名';
COMMENT ON COLUMN infra_api_error_log.request_url IS '请求地址';
COMMENT ON COLUMN infra_api_error_log.request_params IS '请求参数';
COMMENT ON COLUMN infra_api_error_log.user_ip IS '用户 IP';
COMMENT ON COLUMN infra_api_error_log.user_agent IS '浏览器 UA';
COMMENT ON COLUMN infra_api_error_log.exception_time IS '异常发生时间';
COMMENT ON COLUMN infra_api_error_log.exception_name IS '异常名';
COMMENT ON COLUMN infra_api_error_log.exception_message IS '异常导致的消息';
COMMENT ON COLUMN infra_api_error_log.exception_root_cause_message IS '异常导致的根消息';
COMMENT ON COLUMN infra_api_error_log.exception_stack_trace IS '异常的栈轨迹';
COMMENT ON COLUMN infra_api_error_log.exception_class_name IS '异常发生的类全名';
COMMENT ON COLUMN infra_api_error_log.exception_file_name IS '异常发生的类文件';
COMMENT ON COLUMN infra_api_error_log.exception_method_name IS '异常发生的方法名';
COMMENT ON COLUMN infra_api_error_log.exception_line_number IS '异常发生的方法所在行';
COMMENT ON COLUMN infra_api_error_log.process_status IS '处理状态';
COMMENT ON COLUMN infra_api_error_log.process_time IS '处理时间';
COMMENT ON COLUMN infra_api_error_log.process_user_id IS '处理用户编号';
COMMENT ON COLUMN infra_api_error_log.creator IS '创建者';
COMMENT ON COLUMN infra_api_error_log.create_time IS '创建时间';
COMMENT ON COLUMN infra_api_error_log.updater IS '更新者';
COMMENT ON COLUMN infra_api_error_log.update_time IS '更新时间';
COMMENT ON COLUMN infra_api_error_log.deleted IS '是否删除';
COMMENT ON COLUMN infra_api_error_log.tenant_id IS '租户编号';
COMMENT ON TABLE infra_api_error_log IS '系统异常日志';

CREATE SEQUENCE infra_api_error_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_codegen_column
-- ----------------------------
CREATE TABLE infra_codegen_column (
    id number  NOT NULL,
    table_id number  NOT NULL,
    column_name varchar2(200 char)  NULL,
    data_type varchar2(100 char)  NULL,
    column_comment varchar2(500 char)  NULL,
    nullable number(1,0)  NOT NULL,
    primary_key number(1,0)  NOT NULL,
    ordinal_position number  NOT NULL,
    java_type varchar2(32 char)  NULL,
    java_field varchar2(64 char)  NULL,
    dict_type varchar2(200 char) DEFAULT '' NULL,
    example varchar2(64 char) DEFAULT NULL NULL,
    create_operation number(1,0)  NOT NULL,
    update_operation number(1,0)  NOT NULL,
    list_operation number(1,0)  NOT NULL,
    list_operation_condition varchar2(32 char) DEFAULT '=' NULL,
    list_operation_result number(1,0)  NOT NULL,
    html_type varchar2(32 char)  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_codegen_column ADD CONSTRAINT pk_infra_codegen_column PRIMARY KEY (id);

CREATE INDEX idx_infra_codegen_column_01 ON infra_codegen_column (table_id);

COMMENT ON COLUMN infra_codegen_column.id IS '编号';
COMMENT ON COLUMN infra_codegen_column.table_id IS '表编号';
COMMENT ON COLUMN infra_codegen_column.column_name IS '字段名';
COMMENT ON COLUMN infra_codegen_column.data_type IS '字段类型';
COMMENT ON COLUMN infra_codegen_column.column_comment IS '字段描述';
COMMENT ON COLUMN infra_codegen_column.nullable IS '是否允许为空';
COMMENT ON COLUMN infra_codegen_column.primary_key IS '是否主键';
COMMENT ON COLUMN infra_codegen_column.ordinal_position IS '排序';
COMMENT ON COLUMN infra_codegen_column.java_type IS 'Java 属性类型';
COMMENT ON COLUMN infra_codegen_column.java_field IS 'Java 属性名';
COMMENT ON COLUMN infra_codegen_column.dict_type IS '字典类型';
COMMENT ON COLUMN infra_codegen_column.example IS '数据示例';
COMMENT ON COLUMN infra_codegen_column.create_operation IS '是否为 Create 创建操作的字段';
COMMENT ON COLUMN infra_codegen_column.update_operation IS '是否为 Update 更新操作的字段';
COMMENT ON COLUMN infra_codegen_column.list_operation IS '是否为 List 查询操作的字段';
COMMENT ON COLUMN infra_codegen_column.list_operation_condition IS 'List 查询操作的条件类型';
COMMENT ON COLUMN infra_codegen_column.list_operation_result IS '是否为 List 查询操作的返回字段';
COMMENT ON COLUMN infra_codegen_column.html_type IS '显示类型';
COMMENT ON COLUMN infra_codegen_column.creator IS '创建者';
COMMENT ON COLUMN infra_codegen_column.create_time IS '创建时间';
COMMENT ON COLUMN infra_codegen_column.updater IS '更新者';
COMMENT ON COLUMN infra_codegen_column.update_time IS '更新时间';
COMMENT ON COLUMN infra_codegen_column.deleted IS '是否删除';
COMMENT ON TABLE infra_codegen_column IS '代码生成表字段定义';

CREATE SEQUENCE infra_codegen_column_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_codegen_table
-- ----------------------------
CREATE TABLE infra_codegen_table (
    id number  NOT NULL,
    data_source_config_id number  NOT NULL,
    scene smallint DEFAULT 1 NOT NULL,
    table_name varchar2(200 char) DEFAULT '' NULL,
    table_comment varchar2(500 char) DEFAULT '' NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    module_name varchar2(30 char)  NULL,
    business_name varchar2(30 char)  NULL,
    class_name varchar2(100 char) DEFAULT '' NULL,
    class_comment varchar2(50 char)  NULL,
    author varchar2(50 char)  NULL,
    template_type smallint DEFAULT 1 NOT NULL,
    front_type smallint  NOT NULL,
    parent_menu_id number DEFAULT NULL NULL,
    master_table_id number DEFAULT NULL NULL,
    sub_join_column_id number DEFAULT NULL NULL,
    sub_join_many number(1,0) DEFAULT NULL NULL,
    tree_parent_column_id number DEFAULT NULL NULL,
    tree_name_column_id number DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_codegen_table ADD CONSTRAINT pk_infra_codegen_table PRIMARY KEY (id);

COMMENT ON COLUMN infra_codegen_table.id IS '编号';
COMMENT ON COLUMN infra_codegen_table.data_source_config_id IS '数据源配置的编号';
COMMENT ON COLUMN infra_codegen_table.scene IS '生成场景';
COMMENT ON COLUMN infra_codegen_table.table_name IS '表名称';
COMMENT ON COLUMN infra_codegen_table.table_comment IS '表描述';
COMMENT ON COLUMN infra_codegen_table.remark IS '备注';
COMMENT ON COLUMN infra_codegen_table.module_name IS '模块名';
COMMENT ON COLUMN infra_codegen_table.business_name IS '业务名';
COMMENT ON COLUMN infra_codegen_table.class_name IS '类名称';
COMMENT ON COLUMN infra_codegen_table.class_comment IS '类描述';
COMMENT ON COLUMN infra_codegen_table.author IS '作者';
COMMENT ON COLUMN infra_codegen_table.template_type IS '模板类型';
COMMENT ON COLUMN infra_codegen_table.front_type IS '前端类型';
COMMENT ON COLUMN infra_codegen_table.parent_menu_id IS '父菜单编号';
COMMENT ON COLUMN infra_codegen_table.master_table_id IS '主表的编号';
COMMENT ON COLUMN infra_codegen_table.sub_join_column_id IS '子表关联主表的字段编号';
COMMENT ON COLUMN infra_codegen_table.sub_join_many IS '主表与子表是否一对多';
COMMENT ON COLUMN infra_codegen_table.tree_parent_column_id IS '树表的父字段编号';
COMMENT ON COLUMN infra_codegen_table.tree_name_column_id IS '树表的名字字段编号';
COMMENT ON COLUMN infra_codegen_table.creator IS '创建者';
COMMENT ON COLUMN infra_codegen_table.create_time IS '创建时间';
COMMENT ON COLUMN infra_codegen_table.updater IS '更新者';
COMMENT ON COLUMN infra_codegen_table.update_time IS '更新时间';
COMMENT ON COLUMN infra_codegen_table.deleted IS '是否删除';
COMMENT ON TABLE infra_codegen_table IS '代码生成表定义';

CREATE SEQUENCE infra_codegen_table_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_config
-- ----------------------------
CREATE TABLE infra_config (
    id number  NOT NULL,
    category varchar2(50 char)  NULL,
    type smallint  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    config_key varchar2(100 char) DEFAULT '' NULL,
    value varchar2(500 char) DEFAULT '' NULL,
    visible number(1,0)  NOT NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_config ADD CONSTRAINT pk_infra_config PRIMARY KEY (id);

CREATE INDEX idx_infra_config_01 ON infra_config (config_key);

COMMENT ON COLUMN infra_config.id IS '参数主键';
COMMENT ON COLUMN infra_config.category IS '参数分组';
COMMENT ON COLUMN infra_config.type IS '参数类型';
COMMENT ON COLUMN infra_config.name IS '参数名称';
COMMENT ON COLUMN infra_config.config_key IS '参数键名';
COMMENT ON COLUMN infra_config.value IS '参数键值';
COMMENT ON COLUMN infra_config.visible IS '是否可见';
COMMENT ON COLUMN infra_config.remark IS '备注';
COMMENT ON COLUMN infra_config.creator IS '创建者';
COMMENT ON COLUMN infra_config.create_time IS '创建时间';
COMMENT ON COLUMN infra_config.updater IS '更新者';
COMMENT ON COLUMN infra_config.update_time IS '更新时间';
COMMENT ON COLUMN infra_config.deleted IS '是否删除';
COMMENT ON TABLE infra_config IS '参数配置表';

-- ----------------------------
-- Records of infra_config
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE infra_config_seq
    START WITH 67;
-- ----------------------------
-- Table structure for infra_data_source_config
-- ----------------------------
CREATE TABLE infra_data_source_config (
    id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    url clob  NULL,
    username varchar2(255 char)  NULL,
    password varchar2(255 char) DEFAULT '' NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_data_source_config ADD CONSTRAINT pk_infra_data_source_config PRIMARY KEY (id);

COMMENT ON COLUMN infra_data_source_config.id IS '主键编号';
COMMENT ON COLUMN infra_data_source_config.name IS '参数名称';
COMMENT ON COLUMN infra_data_source_config.url IS '数据源连接';
COMMENT ON COLUMN infra_data_source_config.username IS '用户名';
COMMENT ON COLUMN infra_data_source_config.password IS '密码';
COMMENT ON COLUMN infra_data_source_config.creator IS '创建者';
COMMENT ON COLUMN infra_data_source_config.create_time IS '创建时间';
COMMENT ON COLUMN infra_data_source_config.updater IS '更新者';
COMMENT ON COLUMN infra_data_source_config.update_time IS '更新时间';
COMMENT ON COLUMN infra_data_source_config.deleted IS '是否删除';
COMMENT ON TABLE infra_data_source_config IS '数据源配置表';

CREATE SEQUENCE infra_data_source_config_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_file
-- ----------------------------
CREATE TABLE infra_file (
    id number  NOT NULL,
    config_id number DEFAULT NULL NULL,
    name varchar2(256 char) DEFAULT NULL NULL,
    path varchar2(512 char)  NULL,
    url clob  NULL,
    type varchar2(128 char) DEFAULT NULL NULL,
    "size" number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_file ADD CONSTRAINT pk_infra_file PRIMARY KEY (id);

COMMENT ON COLUMN infra_file.id IS '文件编号';
COMMENT ON COLUMN infra_file.config_id IS '配置编号';
COMMENT ON COLUMN infra_file.name IS '文件名';
COMMENT ON COLUMN infra_file.path IS '文件路径';
COMMENT ON COLUMN infra_file.url IS '文件 URL';
COMMENT ON COLUMN infra_file.type IS '文件类型';
COMMENT ON COLUMN infra_file."size" IS '文件大小';
COMMENT ON COLUMN infra_file.creator IS '创建者';
COMMENT ON COLUMN infra_file.create_time IS '创建时间';
COMMENT ON COLUMN infra_file.updater IS '更新者';
COMMENT ON COLUMN infra_file.update_time IS '更新时间';
COMMENT ON COLUMN infra_file.deleted IS '是否删除';
COMMENT ON TABLE infra_file IS '文件表';

CREATE SEQUENCE infra_file_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_file_config
-- ----------------------------
CREATE TABLE infra_file_config (
    id number  NOT NULL,
    name varchar2(63 char)  NULL,
    storage smallint  NOT NULL,
    remark varchar2(255 char) DEFAULT NULL NULL,
    master number(1,0)  NOT NULL,
    config clob  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_file_config ADD CONSTRAINT pk_infra_file_config PRIMARY KEY (id);

COMMENT ON COLUMN infra_file_config.id IS '编号';
COMMENT ON COLUMN infra_file_config.name IS '配置名';
COMMENT ON COLUMN infra_file_config.storage IS '存储器';
COMMENT ON COLUMN infra_file_config.remark IS '备注';
COMMENT ON COLUMN infra_file_config.master IS '是否为主配置';
COMMENT ON COLUMN infra_file_config.config IS '存储配置';
COMMENT ON COLUMN infra_file_config.creator IS '创建者';
COMMENT ON COLUMN infra_file_config.create_time IS '创建时间';
COMMENT ON COLUMN infra_file_config.updater IS '更新者';
COMMENT ON COLUMN infra_file_config.update_time IS '更新时间';
COMMENT ON COLUMN infra_file_config.deleted IS '是否删除';
COMMENT ON TABLE infra_file_config IS '文件配置表';

-- ----------------------------
-- Records of infra_file_config
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE infra_file_config_seq
    START WITH 37;
-- ----------------------------
-- Table structure for infra_file_content
-- ----------------------------
CREATE TABLE infra_file_content (
    id number  NOT NULL,
    config_id number  NOT NULL,
    path varchar2(512 char)  NULL,
    content blob  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_file_content ADD CONSTRAINT pk_infra_file_content PRIMARY KEY (id);

CREATE INDEX idx_infra_file_content_01 ON infra_file_content (config_id, path);

COMMENT ON COLUMN infra_file_content.id IS '编号';
COMMENT ON COLUMN infra_file_content.config_id IS '配置编号';
COMMENT ON COLUMN infra_file_content.path IS '文件路径';
COMMENT ON COLUMN infra_file_content.content IS '文件内容';
COMMENT ON COLUMN infra_file_content.creator IS '创建者';
COMMENT ON COLUMN infra_file_content.create_time IS '创建时间';
COMMENT ON COLUMN infra_file_content.updater IS '更新者';
COMMENT ON COLUMN infra_file_content.update_time IS '更新时间';
COMMENT ON COLUMN infra_file_content.deleted IS '是否删除';
COMMENT ON TABLE infra_file_content IS '文件表';

CREATE SEQUENCE infra_file_content_seq
    START WITH 1;
-- ----------------------------
-- Table structure for infra_job
-- ----------------------------
CREATE TABLE infra_job (
    id number  NOT NULL,
    name varchar2(32 char)  NULL,
    status smallint  NOT NULL,
    handler_name varchar2(64 char)  NULL,
    handler_param varchar2(255 char) DEFAULT NULL NULL,
    cron_expression varchar2(32 char)  NULL,
    retry_count number DEFAULT 0 NOT NULL,
    retry_interval number DEFAULT 0 NOT NULL,
    monitor_timeout number DEFAULT 0 NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_job ADD CONSTRAINT pk_infra_job PRIMARY KEY (id);

COMMENT ON COLUMN infra_job.id IS '任务编号';
COMMENT ON COLUMN infra_job.name IS '任务名称';
COMMENT ON COLUMN infra_job.status IS '任务状态';
COMMENT ON COLUMN infra_job.handler_name IS '处理器的名字';
COMMENT ON COLUMN infra_job.handler_param IS '处理器的参数';
COMMENT ON COLUMN infra_job.cron_expression IS 'CRON 表达式';
COMMENT ON COLUMN infra_job.retry_count IS '重试次数';
COMMENT ON COLUMN infra_job.retry_interval IS '重试间隔';
COMMENT ON COLUMN infra_job.monitor_timeout IS '监控超时时间';
COMMENT ON COLUMN infra_job.creator IS '创建者';
COMMENT ON COLUMN infra_job.create_time IS '创建时间';
COMMENT ON COLUMN infra_job.updater IS '更新者';
COMMENT ON COLUMN infra_job.update_time IS '更新时间';
COMMENT ON COLUMN infra_job.deleted IS '是否删除';
COMMENT ON TABLE infra_job IS '定时任务表';

-- ----------------------------
-- Records of infra_job
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE infra_job_seq
    START WITH 12927;
-- ----------------------------
-- Table structure for infra_job_log
-- ----------------------------
CREATE TABLE infra_job_log (
    id number  NOT NULL,
    job_id number  NOT NULL,
    handler_name varchar2(64 char)  NULL,
    handler_param varchar2(255 char) DEFAULT NULL NULL,
    execute_index smallint DEFAULT 1 NOT NULL,
    begin_time date  NOT NULL,
    end_time date DEFAULT NULL NULL,
    duration number DEFAULT NULL NULL,
    status smallint  NOT NULL,
    result clob DEFAULT '' NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE infra_job_log ADD CONSTRAINT pk_infra_job_log PRIMARY KEY (id);

CREATE INDEX idx_infra_job_log_01 ON infra_job_log (job_id);
CREATE INDEX idx_infra_job_log_02 ON infra_job_log (create_time);

COMMENT ON COLUMN infra_job_log.id IS '日志编号';
COMMENT ON COLUMN infra_job_log.job_id IS '任务编号';
COMMENT ON COLUMN infra_job_log.handler_name IS '处理器的名字';
COMMENT ON COLUMN infra_job_log.handler_param IS '处理器的参数';
COMMENT ON COLUMN infra_job_log.execute_index IS '第几次执行';
COMMENT ON COLUMN infra_job_log.begin_time IS '开始执行时间';
COMMENT ON COLUMN infra_job_log.end_time IS '结束执行时间';
COMMENT ON COLUMN infra_job_log.duration IS '执行时长';
COMMENT ON COLUMN infra_job_log.status IS '任务状态';
COMMENT ON COLUMN infra_job_log.result IS '结果数据';
COMMENT ON COLUMN infra_job_log.creator IS '创建者';
COMMENT ON COLUMN infra_job_log.create_time IS '创建时间';
COMMENT ON COLUMN infra_job_log.updater IS '更新者';
COMMENT ON COLUMN infra_job_log.update_time IS '更新时间';
COMMENT ON COLUMN infra_job_log.deleted IS '是否删除';
COMMENT ON TABLE infra_job_log IS '定时任务日志表';

CREATE SEQUENCE infra_job_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_dept
-- ----------------------------
CREATE TABLE system_dept (
    id number  NOT NULL,
    name varchar2(30 char) DEFAULT '' NULL,
    parent_id number DEFAULT 0 NOT NULL,
    sort number DEFAULT 0 NOT NULL,
    leader_user_id number DEFAULT NULL NULL,
    phone varchar2(11 char) DEFAULT NULL NULL,
    email varchar2(50 char) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_dept ADD CONSTRAINT pk_system_dept PRIMARY KEY (id);

COMMENT ON COLUMN system_dept.id IS '部门id';
COMMENT ON COLUMN system_dept.name IS '部门名称';
COMMENT ON COLUMN system_dept.parent_id IS '父部门id';
COMMENT ON COLUMN system_dept.sort IS '显示顺序';
COMMENT ON COLUMN system_dept.leader_user_id IS '负责人';
COMMENT ON COLUMN system_dept.phone IS '联系电话';
COMMENT ON COLUMN system_dept.email IS '邮箱';
COMMENT ON COLUMN system_dept.status IS '部门状态（0正常 1停用）';
COMMENT ON COLUMN system_dept.creator IS '创建者';
COMMENT ON COLUMN system_dept.create_time IS '创建时间';
COMMENT ON COLUMN system_dept.updater IS '更新者';
COMMENT ON COLUMN system_dept.update_time IS '更新时间';
COMMENT ON COLUMN system_dept.deleted IS '是否删除';
COMMENT ON COLUMN system_dept.tenant_id IS '租户编号';
COMMENT ON TABLE system_dept IS '部门表';

-- ----------------------------
-- Records of system_dept
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_dept_seq
    START WITH 126;
-- ----------------------------
-- Table structure for system_dict_data
-- ----------------------------
CREATE TABLE system_dict_data (
    id number  NOT NULL,
    sort number DEFAULT 0 NOT NULL,
    label varchar2(100 char) DEFAULT '' NULL,
    value varchar2(100 char) DEFAULT '' NULL,
    dict_type varchar2(100 char) DEFAULT '' NULL,
    status smallint DEFAULT 0 NOT NULL,
    color_type varchar2(100 char) DEFAULT '' NULL,
    css_class varchar2(100 char) DEFAULT '' NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_dict_data ADD CONSTRAINT pk_system_dict_data PRIMARY KEY (id);

COMMENT ON COLUMN system_dict_data.id IS '字典编码';
COMMENT ON COLUMN system_dict_data.sort IS '字典排序';
COMMENT ON COLUMN system_dict_data.label IS '字典标签';
COMMENT ON COLUMN system_dict_data.value IS '字典键值';
COMMENT ON COLUMN system_dict_data.dict_type IS '字典类型';
COMMENT ON COLUMN system_dict_data.status IS '状态（0正常 1停用）';
COMMENT ON COLUMN system_dict_data.color_type IS '颜色类型';
COMMENT ON COLUMN system_dict_data.css_class IS 'css 样式';
COMMENT ON COLUMN system_dict_data.remark IS '备注';
COMMENT ON COLUMN system_dict_data.creator IS '创建者';
COMMENT ON COLUMN system_dict_data.create_time IS '创建时间';
COMMENT ON COLUMN system_dict_data.updater IS '更新者';
COMMENT ON COLUMN system_dict_data.update_time IS '更新时间';
COMMENT ON COLUMN system_dict_data.deleted IS '是否删除';
COMMENT ON TABLE system_dict_data IS '字典数据表';

-- ----------------------------
-- Records of system_dict_data
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_dict_data_seq
    START WITH 3228;
-- ----------------------------
-- Table structure for system_dict_type
-- ----------------------------
CREATE TABLE system_dict_type (
    id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    type varchar2(100 char) DEFAULT '' NULL,
    status smallint DEFAULT 0 NOT NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    deleted_time date DEFAULT NULL NULL
);

ALTER TABLE system_dict_type ADD CONSTRAINT pk_system_dict_type PRIMARY KEY (id);

COMMENT ON COLUMN system_dict_type.id IS '字典主键';
COMMENT ON COLUMN system_dict_type.name IS '字典名称';
COMMENT ON COLUMN system_dict_type.type IS '字典类型';
COMMENT ON COLUMN system_dict_type.status IS '状态（0正常 1停用）';
COMMENT ON COLUMN system_dict_type.remark IS '备注';
COMMENT ON COLUMN system_dict_type.creator IS '创建者';
COMMENT ON COLUMN system_dict_type.create_time IS '创建时间';
COMMENT ON COLUMN system_dict_type.updater IS '更新者';
COMMENT ON COLUMN system_dict_type.update_time IS '更新时间';
COMMENT ON COLUMN system_dict_type.deleted IS '是否删除';
COMMENT ON COLUMN system_dict_type.deleted_time IS '删除时间';
COMMENT ON TABLE system_dict_type IS '字典类型表';

-- ----------------------------
-- Records of system_dict_type
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_dict_type_seq
    START WITH 667;
-- ----------------------------
-- Table structure for system_login_log
-- ----------------------------
CREATE TABLE system_login_log (
    id number  NOT NULL,
    log_type number  NOT NULL,
    trace_id varchar2(64 char) DEFAULT '' NULL,
    user_id number DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    username varchar2(50 char) DEFAULT '' NULL,
    result smallint  NOT NULL,
    user_ip varchar2(50 char)  NULL,
    user_agent varchar2(512 char)  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_login_log ADD CONSTRAINT pk_system_login_log PRIMARY KEY (id);

CREATE INDEX idx_system_login_log_01 ON system_login_log (username);
CREATE INDEX idx_system_login_log_02 ON system_login_log (create_time);

COMMENT ON COLUMN system_login_log.id IS '访问ID';
COMMENT ON COLUMN system_login_log.log_type IS '日志类型';
COMMENT ON COLUMN system_login_log.trace_id IS '链路追踪编号';
COMMENT ON COLUMN system_login_log.user_id IS '用户编号';
COMMENT ON COLUMN system_login_log.user_type IS '用户类型';
COMMENT ON COLUMN system_login_log.username IS '用户账号';
COMMENT ON COLUMN system_login_log.result IS '登陆结果';
COMMENT ON COLUMN system_login_log.user_ip IS '用户 IP';
COMMENT ON COLUMN system_login_log.user_agent IS '浏览器 UA';
COMMENT ON COLUMN system_login_log.creator IS '创建者';
COMMENT ON COLUMN system_login_log.create_time IS '创建时间';
COMMENT ON COLUMN system_login_log.updater IS '更新者';
COMMENT ON COLUMN system_login_log.update_time IS '更新时间';
COMMENT ON COLUMN system_login_log.deleted IS '是否删除';
COMMENT ON COLUMN system_login_log.tenant_id IS '租户编号';
COMMENT ON TABLE system_login_log IS '系统访问记录';

CREATE SEQUENCE system_login_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_mail_account
-- ----------------------------
CREATE TABLE system_mail_account (
    id number  NOT NULL,
    mail varchar2(255 char)  NULL,
    username varchar2(255 char)  NULL,
    password varchar2(255 char)  NULL,
    host varchar2(255 char)  NULL,
    port number  NOT NULL,
    ssl_enable number(1,0) DEFAULT '0' NOT NULL,
    starttls_enable number(1,0) DEFAULT '0' NOT NULL,
    timeout number DEFAULT 0 NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_mail_account ADD CONSTRAINT pk_system_mail_account PRIMARY KEY (id);

COMMENT ON COLUMN system_mail_account.id IS '主键';
COMMENT ON COLUMN system_mail_account.mail IS '邮箱';
COMMENT ON COLUMN system_mail_account.username IS '用户名';
COMMENT ON COLUMN system_mail_account.password IS '密码';
COMMENT ON COLUMN system_mail_account.host IS 'SMTP 服务器域名';
COMMENT ON COLUMN system_mail_account.port IS 'SMTP 服务器端口';
COMMENT ON COLUMN system_mail_account.ssl_enable IS '是否开启 SSL';
COMMENT ON COLUMN system_mail_account.starttls_enable IS '是否开启 STARTTLS';
COMMENT ON COLUMN system_mail_account.timeout IS 'SMTP读取超时，毫秒，0表示不限制';
COMMENT ON COLUMN system_mail_account.creator IS '创建者';
COMMENT ON COLUMN system_mail_account.create_time IS '创建时间';
COMMENT ON COLUMN system_mail_account.updater IS '更新者';
COMMENT ON COLUMN system_mail_account.update_time IS '更新时间';
COMMENT ON COLUMN system_mail_account.deleted IS '是否删除';
COMMENT ON TABLE system_mail_account IS '邮箱账号表';

-- ----------------------------
-- Records of system_mail_account
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_mail_account_seq
    START WITH 5;
-- ----------------------------
-- Table structure for system_mail_log
-- ----------------------------
CREATE TABLE system_mail_log (
    id number  NOT NULL,
    user_id number DEFAULT NULL NULL,
    user_type smallint DEFAULT NULL NULL,
    to_mails clob  NULL,
    cc_mails clob DEFAULT NULL NULL,
    bcc_mails clob DEFAULT NULL NULL,
    account_id number  NOT NULL,
    from_mail varchar2(255 char)  NULL,
    template_id number  NOT NULL,
    template_code varchar2(63 char)  NULL,
    template_nickname varchar2(255 char) DEFAULT NULL NULL,
    template_title varchar2(255 char)  NULL,
    template_content clob  NULL,
    template_params varchar2(255 char)  NULL,
    send_status smallint DEFAULT 0 NOT NULL,
    send_time date DEFAULT NULL NULL,
    send_message_id varchar2(255 char) DEFAULT NULL NULL,
    send_exception clob DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_mail_log ADD CONSTRAINT pk_system_mail_log PRIMARY KEY (id);

COMMENT ON COLUMN system_mail_log.id IS '编号';
COMMENT ON COLUMN system_mail_log.user_id IS '用户编号';
COMMENT ON COLUMN system_mail_log.user_type IS '用户类型';
COMMENT ON COLUMN system_mail_log.to_mails IS '接收邮箱地址';
COMMENT ON COLUMN system_mail_log.cc_mails IS '抄送邮箱地址';
COMMENT ON COLUMN system_mail_log.bcc_mails IS '密送邮箱地址';
COMMENT ON COLUMN system_mail_log.account_id IS '邮箱账号编号';
COMMENT ON COLUMN system_mail_log.from_mail IS '发送邮箱地址';
COMMENT ON COLUMN system_mail_log.template_id IS '模板编号';
COMMENT ON COLUMN system_mail_log.template_code IS '模板编码';
COMMENT ON COLUMN system_mail_log.template_nickname IS '模版发送人名称';
COMMENT ON COLUMN system_mail_log.template_title IS '邮件标题';
COMMENT ON COLUMN system_mail_log.template_content IS '邮件内容';
COMMENT ON COLUMN system_mail_log.template_params IS '邮件参数';
COMMENT ON COLUMN system_mail_log.send_status IS '发送状态';
COMMENT ON COLUMN system_mail_log.send_time IS '发送时间';
COMMENT ON COLUMN system_mail_log.send_message_id IS '发送返回的消息 ID';
COMMENT ON COLUMN system_mail_log.send_exception IS '发送异常';
COMMENT ON COLUMN system_mail_log.creator IS '创建者';
COMMENT ON COLUMN system_mail_log.create_time IS '创建时间';
COMMENT ON COLUMN system_mail_log.updater IS '更新者';
COMMENT ON COLUMN system_mail_log.update_time IS '更新时间';
COMMENT ON COLUMN system_mail_log.deleted IS '是否删除';
COMMENT ON TABLE system_mail_log IS '邮件日志表';

CREATE SEQUENCE system_mail_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_mail_template
-- ----------------------------
CREATE TABLE system_mail_template (
    id number  NOT NULL,
    name varchar2(63 char)  NULL,
    code varchar2(63 char)  NULL,
    account_id number  NOT NULL,
    nickname varchar2(255 char) DEFAULT NULL NULL,
    title varchar2(255 char)  NULL,
    content clob  NULL,
    params varchar2(255 char)  NULL,
    status smallint  NOT NULL,
    remark varchar2(255 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_mail_template ADD CONSTRAINT pk_system_mail_template PRIMARY KEY (id);

COMMENT ON COLUMN system_mail_template.id IS '编号';
COMMENT ON COLUMN system_mail_template.name IS '模板名称';
COMMENT ON COLUMN system_mail_template.code IS '模板编码';
COMMENT ON COLUMN system_mail_template.account_id IS '发送的邮箱账号编号';
COMMENT ON COLUMN system_mail_template.nickname IS '发送人名称';
COMMENT ON COLUMN system_mail_template.title IS '模板标题';
COMMENT ON COLUMN system_mail_template.content IS '模板内容';
COMMENT ON COLUMN system_mail_template.params IS '参数数组';
COMMENT ON COLUMN system_mail_template.status IS '开启状态';
COMMENT ON COLUMN system_mail_template.remark IS '备注';
COMMENT ON COLUMN system_mail_template.creator IS '创建者';
COMMENT ON COLUMN system_mail_template.create_time IS '创建时间';
COMMENT ON COLUMN system_mail_template.updater IS '更新者';
COMMENT ON COLUMN system_mail_template.update_time IS '更新时间';
COMMENT ON COLUMN system_mail_template.deleted IS '是否删除';
COMMENT ON TABLE system_mail_template IS '邮件模版表';

-- ----------------------------
-- Records of system_mail_template
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_mail_template_seq
    START WITH 16;
-- ----------------------------
-- Table structure for system_menu
-- ----------------------------
CREATE TABLE system_menu (
    id number  NOT NULL,
    name varchar2(50 char)  NULL,
    permission varchar2(100 char) DEFAULT '' NULL,
    type smallint  NOT NULL,
    sort number DEFAULT 0 NOT NULL,
    parent_id number DEFAULT 0 NOT NULL,
    path varchar2(200 char) DEFAULT '' NULL,
    icon varchar2(100 char) DEFAULT '#' NULL,
    component varchar2(255 char) DEFAULT NULL NULL,
    component_name varchar2(255 char) DEFAULT NULL NULL,
    status smallint DEFAULT 0 NOT NULL,
    visible number(1,0) DEFAULT '1' NOT NULL,
    keep_alive number(1,0) DEFAULT '1' NOT NULL,
    always_show number(1,0) DEFAULT '1' NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_menu ADD CONSTRAINT pk_system_menu PRIMARY KEY (id);

COMMENT ON COLUMN system_menu.id IS '菜单ID';
COMMENT ON COLUMN system_menu.name IS '菜单名称';
COMMENT ON COLUMN system_menu.permission IS '权限标识';
COMMENT ON COLUMN system_menu.type IS '菜单类型';
COMMENT ON COLUMN system_menu.sort IS '显示顺序';
COMMENT ON COLUMN system_menu.parent_id IS '父菜单ID';
COMMENT ON COLUMN system_menu.path IS '路由地址';
COMMENT ON COLUMN system_menu.icon IS '菜单图标';
COMMENT ON COLUMN system_menu.component IS '组件路径';
COMMENT ON COLUMN system_menu.component_name IS '组件名';
COMMENT ON COLUMN system_menu.status IS '菜单状态';
COMMENT ON COLUMN system_menu.visible IS '是否可见';
COMMENT ON COLUMN system_menu.keep_alive IS '是否缓存';
COMMENT ON COLUMN system_menu.always_show IS '是否总是显示';
COMMENT ON COLUMN system_menu.creator IS '创建者';
COMMENT ON COLUMN system_menu.create_time IS '创建时间';
COMMENT ON COLUMN system_menu.updater IS '更新者';
COMMENT ON COLUMN system_menu.update_time IS '更新时间';
COMMENT ON COLUMN system_menu.deleted IS '是否删除';
COMMENT ON TABLE system_menu IS '菜单权限表';

-- ----------------------------
-- Records of system_menu
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_menu_seq
    START WITH 25538;
-- ----------------------------
-- Table structure for system_notice
-- ----------------------------
CREATE TABLE system_notice (
    id number  NOT NULL,
    title varchar2(50 char)  NULL,
    content clob  NULL,
    type smallint  NOT NULL,
    status smallint DEFAULT 0 NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_notice ADD CONSTRAINT pk_system_notice PRIMARY KEY (id);

COMMENT ON COLUMN system_notice.id IS '公告ID';
COMMENT ON COLUMN system_notice.title IS '公告标题';
COMMENT ON COLUMN system_notice.content IS '公告内容';
COMMENT ON COLUMN system_notice.type IS '公告类型（1通知 2公告）';
COMMENT ON COLUMN system_notice.status IS '公告状态（0正常 1关闭）';
COMMENT ON COLUMN system_notice.creator IS '创建者';
COMMENT ON COLUMN system_notice.create_time IS '创建时间';
COMMENT ON COLUMN system_notice.updater IS '更新者';
COMMENT ON COLUMN system_notice.update_time IS '更新时间';
COMMENT ON COLUMN system_notice.deleted IS '是否删除';
COMMENT ON COLUMN system_notice.tenant_id IS '租户编号';
COMMENT ON TABLE system_notice IS '通知公告表';

-- ----------------------------
-- Records of system_notice
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_notice_seq
    START WITH 5;
-- ----------------------------
-- Table structure for system_notify_message
-- ----------------------------
CREATE TABLE system_notify_message (
    id number  NOT NULL,
    user_id number  NOT NULL,
    user_type smallint  NOT NULL,
    template_id number  NOT NULL,
    template_code varchar2(64 char)  NULL,
    template_nickname varchar2(63 char)  NULL,
    template_content clob  NULL,
    template_type number  NOT NULL,
    template_params varchar2(255 char)  NULL,
    read_status number(1,0)  NOT NULL,
    read_time date DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_notify_message ADD CONSTRAINT pk_system_notify_message PRIMARY KEY (id);

CREATE INDEX idx_system_notify_message_01 ON system_notify_message (user_id, user_type, read_status);

COMMENT ON COLUMN system_notify_message.id IS '用户ID';
COMMENT ON COLUMN system_notify_message.user_id IS '用户id';
COMMENT ON COLUMN system_notify_message.user_type IS '用户类型';
COMMENT ON COLUMN system_notify_message.template_id IS '模版编号';
COMMENT ON COLUMN system_notify_message.template_code IS '模板编码';
COMMENT ON COLUMN system_notify_message.template_nickname IS '模版发送人名称';
COMMENT ON COLUMN system_notify_message.template_content IS '模版内容';
COMMENT ON COLUMN system_notify_message.template_type IS '模版类型';
COMMENT ON COLUMN system_notify_message.template_params IS '模版参数';
COMMENT ON COLUMN system_notify_message.read_status IS '是否已读';
COMMENT ON COLUMN system_notify_message.read_time IS '阅读时间';
COMMENT ON COLUMN system_notify_message.creator IS '创建者';
COMMENT ON COLUMN system_notify_message.create_time IS '创建时间';
COMMENT ON COLUMN system_notify_message.updater IS '更新者';
COMMENT ON COLUMN system_notify_message.update_time IS '更新时间';
COMMENT ON COLUMN system_notify_message.deleted IS '是否删除';
COMMENT ON COLUMN system_notify_message.tenant_id IS '租户编号';
COMMENT ON TABLE system_notify_message IS '站内信消息表';

-- ----------------------------
-- Records of system_notify_message
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_notify_message_seq
    START WITH 97;
-- ----------------------------
-- Table structure for system_notify_template
-- ----------------------------
CREATE TABLE system_notify_template (
    id number  NOT NULL,
    name varchar2(63 char)  NULL,
    code varchar2(64 char)  NULL,
    nickname varchar2(255 char)  NULL,
    content clob  NULL,
    type smallint  NOT NULL,
    params varchar2(255 char) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    remark varchar2(255 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_notify_template ADD CONSTRAINT pk_system_notify_template PRIMARY KEY (id);

COMMENT ON COLUMN system_notify_template.id IS '主键';
COMMENT ON COLUMN system_notify_template.name IS '模板名称';
COMMENT ON COLUMN system_notify_template.code IS '模版编码';
COMMENT ON COLUMN system_notify_template.nickname IS '发送人名称';
COMMENT ON COLUMN system_notify_template.content IS '模版内容';
COMMENT ON COLUMN system_notify_template.type IS '类型';
COMMENT ON COLUMN system_notify_template.params IS '参数数组';
COMMENT ON COLUMN system_notify_template.status IS '状态';
COMMENT ON COLUMN system_notify_template.remark IS '备注';
COMMENT ON COLUMN system_notify_template.creator IS '创建者';
COMMENT ON COLUMN system_notify_template.create_time IS '创建时间';
COMMENT ON COLUMN system_notify_template.updater IS '更新者';
COMMENT ON COLUMN system_notify_template.update_time IS '更新时间';
COMMENT ON COLUMN system_notify_template.deleted IS '是否删除';
COMMENT ON TABLE system_notify_template IS '站内信模板表';

CREATE SEQUENCE system_notify_template_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_oauth2_access_token
-- ----------------------------
CREATE TABLE system_oauth2_access_token (
    id number  NOT NULL,
    user_id number  NOT NULL,
    user_type smallint  NOT NULL,
    user_info varchar2(512 char)  NULL,
    access_token varchar2(255 char)  NULL,
    refresh_token varchar2(32 char)  NULL,
    client_id varchar2(255 char)  NULL,
    scopes varchar2(255 char) DEFAULT NULL NULL,
    expires_time date  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_oauth2_access_token ADD CONSTRAINT pk_system_oauth2_access_token PRIMARY KEY (id);

CREATE INDEX idx_system_oauth2_acces_02b420 ON system_oauth2_access_token (access_token);
CREATE INDEX idx_system_oauth2_acces_d66daa ON system_oauth2_access_token (refresh_token);

COMMENT ON COLUMN system_oauth2_access_token.id IS '编号';
COMMENT ON COLUMN system_oauth2_access_token.user_id IS '用户编号';
COMMENT ON COLUMN system_oauth2_access_token.user_type IS '用户类型';
COMMENT ON COLUMN system_oauth2_access_token.user_info IS '用户信息';
COMMENT ON COLUMN system_oauth2_access_token.access_token IS '访问令牌';
COMMENT ON COLUMN system_oauth2_access_token.refresh_token IS '刷新令牌';
COMMENT ON COLUMN system_oauth2_access_token.client_id IS '客户端编号';
COMMENT ON COLUMN system_oauth2_access_token.scopes IS '授权范围';
COMMENT ON COLUMN system_oauth2_access_token.expires_time IS '过期时间';
COMMENT ON COLUMN system_oauth2_access_token.creator IS '创建者';
COMMENT ON COLUMN system_oauth2_access_token.create_time IS '创建时间';
COMMENT ON COLUMN system_oauth2_access_token.updater IS '更新者';
COMMENT ON COLUMN system_oauth2_access_token.update_time IS '更新时间';
COMMENT ON COLUMN system_oauth2_access_token.deleted IS '是否删除';
COMMENT ON COLUMN system_oauth2_access_token.tenant_id IS '租户编号';
COMMENT ON TABLE system_oauth2_access_token IS 'OAuth2 访问令牌';

CREATE SEQUENCE system_oauth2_access_token_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_oauth2_approve
-- ----------------------------
CREATE TABLE system_oauth2_approve (
    id number  NOT NULL,
    user_id number  NOT NULL,
    user_type smallint  NOT NULL,
    client_id varchar2(255 char)  NULL,
    scope varchar2(255 char) DEFAULT '' NULL,
    approved number(1,0) DEFAULT '0' NOT NULL,
    expires_time date  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_oauth2_approve ADD CONSTRAINT pk_system_oauth2_approve PRIMARY KEY (id);

CREATE INDEX idx_system_oauth2_approve_01 ON system_oauth2_approve (user_id, user_type, client_id);

COMMENT ON COLUMN system_oauth2_approve.id IS '编号';
COMMENT ON COLUMN system_oauth2_approve.user_id IS '用户编号';
COMMENT ON COLUMN system_oauth2_approve.user_type IS '用户类型';
COMMENT ON COLUMN system_oauth2_approve.client_id IS '客户端编号';
COMMENT ON COLUMN system_oauth2_approve.scope IS '授权范围';
COMMENT ON COLUMN system_oauth2_approve.approved IS '是否接受';
COMMENT ON COLUMN system_oauth2_approve.expires_time IS '过期时间';
COMMENT ON COLUMN system_oauth2_approve.creator IS '创建者';
COMMENT ON COLUMN system_oauth2_approve.create_time IS '创建时间';
COMMENT ON COLUMN system_oauth2_approve.updater IS '更新者';
COMMENT ON COLUMN system_oauth2_approve.update_time IS '更新时间';
COMMENT ON COLUMN system_oauth2_approve.deleted IS '是否删除';
COMMENT ON COLUMN system_oauth2_approve.tenant_id IS '租户编号';
COMMENT ON TABLE system_oauth2_approve IS 'OAuth2 批准表';

CREATE SEQUENCE system_oauth2_approve_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_oauth2_client
-- ----------------------------
CREATE TABLE system_oauth2_client (
    id number  NOT NULL,
    client_id varchar2(255 char)  NULL,
    secret varchar2(255 char)  NULL,
    name varchar2(255 char)  NULL,
    logo varchar2(255 char)  NULL,
    description varchar2(255 char) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    access_token_validity_seconds number  NOT NULL,
    refresh_token_validity_seconds number  NOT NULL,
    redirect_uris varchar2(255 char)  NULL,
    authorized_grant_types varchar2(255 char)  NULL,
    scopes varchar2(255 char) DEFAULT NULL NULL,
    auto_approve_scopes varchar2(255 char) DEFAULT NULL NULL,
    authorities varchar2(255 char) DEFAULT NULL NULL,
    resource_ids varchar2(255 char) DEFAULT NULL NULL,
    additional_information clob DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_oauth2_client ADD CONSTRAINT pk_system_oauth2_client PRIMARY KEY (id);

CREATE INDEX idx_system_oauth2_client_01 ON system_oauth2_client (client_id);

COMMENT ON COLUMN system_oauth2_client.id IS '编号';
COMMENT ON COLUMN system_oauth2_client.client_id IS '客户端编号';
COMMENT ON COLUMN system_oauth2_client.secret IS '客户端密钥';
COMMENT ON COLUMN system_oauth2_client.name IS '应用名';
COMMENT ON COLUMN system_oauth2_client.logo IS '应用图标';
COMMENT ON COLUMN system_oauth2_client.description IS '应用描述';
COMMENT ON COLUMN system_oauth2_client.status IS '状态';
COMMENT ON COLUMN system_oauth2_client.access_token_validity_seconds IS '访问令牌的有效期';
COMMENT ON COLUMN system_oauth2_client.refresh_token_validity_seconds IS '刷新令牌的有效期';
COMMENT ON COLUMN system_oauth2_client.redirect_uris IS '可重定向的 URI 地址';
COMMENT ON COLUMN system_oauth2_client.authorized_grant_types IS '授权类型';
COMMENT ON COLUMN system_oauth2_client.scopes IS '授权范围';
COMMENT ON COLUMN system_oauth2_client.auto_approve_scopes IS '自动通过的授权范围';
COMMENT ON COLUMN system_oauth2_client.authorities IS '权限';
COMMENT ON COLUMN system_oauth2_client.resource_ids IS '资源';
COMMENT ON COLUMN system_oauth2_client.additional_information IS '附加信息';
COMMENT ON COLUMN system_oauth2_client.creator IS '创建者';
COMMENT ON COLUMN system_oauth2_client.create_time IS '创建时间';
COMMENT ON COLUMN system_oauth2_client.updater IS '更新者';
COMMENT ON COLUMN system_oauth2_client.update_time IS '更新时间';
COMMENT ON COLUMN system_oauth2_client.deleted IS '是否删除';
COMMENT ON TABLE system_oauth2_client IS 'OAuth2 客户端表';

-- ----------------------------
-- Records of system_oauth2_client
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_oauth2_client_seq
    START WITH 43;
-- ----------------------------
-- Table structure for system_oauth2_code
-- ----------------------------
CREATE TABLE system_oauth2_code (
    id number  NOT NULL,
    user_id number  NOT NULL,
    user_type smallint  NOT NULL,
    code varchar2(32 char)  NULL,
    client_id varchar2(255 char)  NULL,
    scopes varchar2(255 char) DEFAULT '' NULL,
    expires_time date  NOT NULL,
    redirect_uri varchar2(255 char) DEFAULT NULL NULL,
    state varchar2(255 char) DEFAULT '' NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_oauth2_code ADD CONSTRAINT pk_system_oauth2_code PRIMARY KEY (id);

CREATE INDEX idx_system_oauth2_code_01 ON system_oauth2_code (code);

COMMENT ON COLUMN system_oauth2_code.id IS '编号';
COMMENT ON COLUMN system_oauth2_code.user_id IS '用户编号';
COMMENT ON COLUMN system_oauth2_code.user_type IS '用户类型';
COMMENT ON COLUMN system_oauth2_code.code IS '授权码';
COMMENT ON COLUMN system_oauth2_code.client_id IS '客户端编号';
COMMENT ON COLUMN system_oauth2_code.scopes IS '授权范围';
COMMENT ON COLUMN system_oauth2_code.expires_time IS '过期时间';
COMMENT ON COLUMN system_oauth2_code.redirect_uri IS '可重定向的 URI 地址';
COMMENT ON COLUMN system_oauth2_code.state IS '状态';
COMMENT ON COLUMN system_oauth2_code.creator IS '创建者';
COMMENT ON COLUMN system_oauth2_code.create_time IS '创建时间';
COMMENT ON COLUMN system_oauth2_code.updater IS '更新者';
COMMENT ON COLUMN system_oauth2_code.update_time IS '更新时间';
COMMENT ON COLUMN system_oauth2_code.deleted IS '是否删除';
COMMENT ON COLUMN system_oauth2_code.tenant_id IS '租户编号';
COMMENT ON TABLE system_oauth2_code IS 'OAuth2 授权码表';

CREATE SEQUENCE system_oauth2_code_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_oauth2_refresh_token
-- ----------------------------
CREATE TABLE system_oauth2_refresh_token (
    id number  NOT NULL,
    user_id number  NOT NULL,
    refresh_token varchar2(32 char)  NULL,
    user_type smallint  NOT NULL,
    client_id varchar2(255 char)  NULL,
    scopes varchar2(255 char) DEFAULT NULL NULL,
    expires_time date  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_oauth2_refresh_token ADD CONSTRAINT pk_system_oauth2_refresh_token PRIMARY KEY (id);

CREATE INDEX idx_system_oauth2_refre_8f9088 ON system_oauth2_refresh_token (refresh_token);

COMMENT ON COLUMN system_oauth2_refresh_token.id IS '编号';
COMMENT ON COLUMN system_oauth2_refresh_token.user_id IS '用户编号';
COMMENT ON COLUMN system_oauth2_refresh_token.refresh_token IS '刷新令牌';
COMMENT ON COLUMN system_oauth2_refresh_token.user_type IS '用户类型';
COMMENT ON COLUMN system_oauth2_refresh_token.client_id IS '客户端编号';
COMMENT ON COLUMN system_oauth2_refresh_token.scopes IS '授权范围';
COMMENT ON COLUMN system_oauth2_refresh_token.expires_time IS '过期时间';
COMMENT ON COLUMN system_oauth2_refresh_token.creator IS '创建者';
COMMENT ON COLUMN system_oauth2_refresh_token.create_time IS '创建时间';
COMMENT ON COLUMN system_oauth2_refresh_token.updater IS '更新者';
COMMENT ON COLUMN system_oauth2_refresh_token.update_time IS '更新时间';
COMMENT ON COLUMN system_oauth2_refresh_token.deleted IS '是否删除';
COMMENT ON COLUMN system_oauth2_refresh_token.tenant_id IS '租户编号';
COMMENT ON TABLE system_oauth2_refresh_token IS 'OAuth2 刷新令牌';

CREATE SEQUENCE system_oauth2_refresh_t_d1db7c
    START WITH 1;
-- ----------------------------
-- Table structure for system_operate_log
-- ----------------------------
CREATE TABLE system_operate_log (
    id number  NOT NULL,
    trace_id varchar2(64 char) DEFAULT '' NULL,
    user_id number  NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    type varchar2(50 char)  NULL,
    sub_type varchar2(50 char)  NULL,
    biz_id number  NOT NULL,
    action clob DEFAULT '' NULL,
    success number(1,0) DEFAULT '1' NOT NULL,
    extra clob DEFAULT '' NULL,
    request_method varchar2(16 char) DEFAULT '' NULL,
    request_url varchar2(255 char) DEFAULT '' NULL,
    user_ip varchar2(50 char) DEFAULT NULL NULL,
    user_agent varchar2(512 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_operate_log ADD CONSTRAINT pk_system_operate_log PRIMARY KEY (id);

CREATE INDEX idx_system_operate_log_01 ON system_operate_log (user_id);
CREATE INDEX idx_system_operate_log_02 ON system_operate_log (create_time);

COMMENT ON COLUMN system_operate_log.id IS '日志主键';
COMMENT ON COLUMN system_operate_log.trace_id IS '链路追踪编号';
COMMENT ON COLUMN system_operate_log.user_id IS '用户编号';
COMMENT ON COLUMN system_operate_log.user_type IS '用户类型';
COMMENT ON COLUMN system_operate_log.type IS '操作模块类型';
COMMENT ON COLUMN system_operate_log.sub_type IS '操作名';
COMMENT ON COLUMN system_operate_log.biz_id IS '操作数据模块编号';
COMMENT ON COLUMN system_operate_log.action IS '操作内容';
COMMENT ON COLUMN system_operate_log.success IS '操作结果';
COMMENT ON COLUMN system_operate_log.extra IS '拓展字段';
COMMENT ON COLUMN system_operate_log.request_method IS '请求方法名';
COMMENT ON COLUMN system_operate_log.request_url IS '请求地址';
COMMENT ON COLUMN system_operate_log.user_ip IS '用户 IP';
COMMENT ON COLUMN system_operate_log.user_agent IS '浏览器 UA';
COMMENT ON COLUMN system_operate_log.creator IS '创建者';
COMMENT ON COLUMN system_operate_log.create_time IS '创建时间';
COMMENT ON COLUMN system_operate_log.updater IS '更新者';
COMMENT ON COLUMN system_operate_log.update_time IS '更新时间';
COMMENT ON COLUMN system_operate_log.deleted IS '是否删除';
COMMENT ON COLUMN system_operate_log.tenant_id IS '租户编号';
COMMENT ON TABLE system_operate_log IS '操作日志记录 V2 版本';

CREATE SEQUENCE system_operate_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_post
-- ----------------------------
CREATE TABLE system_post (
    id number  NOT NULL,
    code varchar2(64 char)  NULL,
    name varchar2(50 char)  NULL,
    sort number  NOT NULL,
    status smallint  NOT NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_post ADD CONSTRAINT pk_system_post PRIMARY KEY (id);

COMMENT ON COLUMN system_post.id IS '岗位ID';
COMMENT ON COLUMN system_post.code IS '岗位编码';
COMMENT ON COLUMN system_post.name IS '岗位名称';
COMMENT ON COLUMN system_post.sort IS '显示顺序';
COMMENT ON COLUMN system_post.status IS '状态（0正常 1停用）';
COMMENT ON COLUMN system_post.remark IS '备注';
COMMENT ON COLUMN system_post.creator IS '创建者';
COMMENT ON COLUMN system_post.create_time IS '创建时间';
COMMENT ON COLUMN system_post.updater IS '更新者';
COMMENT ON COLUMN system_post.update_time IS '更新时间';
COMMENT ON COLUMN system_post.deleted IS '是否删除';
COMMENT ON COLUMN system_post.tenant_id IS '租户编号';
COMMENT ON TABLE system_post IS '岗位信息表';

-- ----------------------------
-- Records of system_post
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_post_seq
    START WITH 8;
-- ----------------------------
-- Table structure for system_role
-- ----------------------------
CREATE TABLE system_role (
    id number  NOT NULL,
    name varchar2(30 char)  NULL,
    code varchar2(100 char)  NULL,
    sort number  NOT NULL,
    data_scope smallint DEFAULT 1 NOT NULL,
    data_scope_dept_ids varchar2(500 char) DEFAULT '' NULL,
    status smallint  NOT NULL,
    type smallint  NOT NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_role ADD CONSTRAINT pk_system_role PRIMARY KEY (id);

COMMENT ON COLUMN system_role.id IS '角色ID';
COMMENT ON COLUMN system_role.name IS '角色名称';
COMMENT ON COLUMN system_role.code IS '角色权限字符串';
COMMENT ON COLUMN system_role.sort IS '显示顺序';
COMMENT ON COLUMN system_role.data_scope IS '数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限）';
COMMENT ON COLUMN system_role.data_scope_dept_ids IS '数据范围(指定部门数组)';
COMMENT ON COLUMN system_role.status IS '角色状态（0正常 1停用）';
COMMENT ON COLUMN system_role.type IS '角色类型';
COMMENT ON COLUMN system_role.remark IS '备注';
COMMENT ON COLUMN system_role.creator IS '创建者';
COMMENT ON COLUMN system_role.create_time IS '创建时间';
COMMENT ON COLUMN system_role.updater IS '更新者';
COMMENT ON COLUMN system_role.update_time IS '更新时间';
COMMENT ON COLUMN system_role.deleted IS '是否删除';
COMMENT ON COLUMN system_role.tenant_id IS '租户编号';
COMMENT ON TABLE system_role IS '角色信息表';

-- ----------------------------
-- Records of system_role
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_role_seq
    START WITH 241;
-- ----------------------------
-- Table structure for system_role_menu
-- ----------------------------
CREATE TABLE system_role_menu (
    id number  NOT NULL,
    role_id number  NOT NULL,
    menu_id number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_role_menu ADD CONSTRAINT pk_system_role_menu PRIMARY KEY (id);

CREATE INDEX idx_system_role_menu_01 ON system_role_menu (role_id);

COMMENT ON COLUMN system_role_menu.id IS '自增编号';
COMMENT ON COLUMN system_role_menu.role_id IS '角色ID';
COMMENT ON COLUMN system_role_menu.menu_id IS '菜单ID';
COMMENT ON COLUMN system_role_menu.creator IS '创建者';
COMMENT ON COLUMN system_role_menu.create_time IS '创建时间';
COMMENT ON COLUMN system_role_menu.updater IS '更新者';
COMMENT ON COLUMN system_role_menu.update_time IS '更新时间';
COMMENT ON COLUMN system_role_menu.deleted IS '是否删除';
COMMENT ON COLUMN system_role_menu.tenant_id IS '租户编号';
COMMENT ON TABLE system_role_menu IS '角色和菜单关联表';

-- ----------------------------
-- Records of system_role_menu
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_role_menu_seq
    START WITH 13673;
-- ----------------------------
-- Table structure for system_sms_channel
-- ----------------------------
CREATE TABLE system_sms_channel (
    id number  NOT NULL,
    signature varchar2(12 char)  NULL,
    code varchar2(63 char)  NULL,
    status smallint  NOT NULL,
    remark varchar2(255 char) DEFAULT NULL NULL,
    api_key varchar2(128 char)  NULL,
    api_secret varchar2(128 char) DEFAULT NULL NULL,
    callback_url varchar2(255 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_sms_channel ADD CONSTRAINT pk_system_sms_channel PRIMARY KEY (id);

COMMENT ON COLUMN system_sms_channel.id IS '编号';
COMMENT ON COLUMN system_sms_channel.signature IS '短信签名';
COMMENT ON COLUMN system_sms_channel.code IS '渠道编码';
COMMENT ON COLUMN system_sms_channel.status IS '开启状态';
COMMENT ON COLUMN system_sms_channel.remark IS '备注';
COMMENT ON COLUMN system_sms_channel.api_key IS '短信 API 的账号';
COMMENT ON COLUMN system_sms_channel.api_secret IS '短信 API 的秘钥';
COMMENT ON COLUMN system_sms_channel.callback_url IS '短信发送回调 URL';
COMMENT ON COLUMN system_sms_channel.creator IS '创建者';
COMMENT ON COLUMN system_sms_channel.create_time IS '创建时间';
COMMENT ON COLUMN system_sms_channel.updater IS '更新者';
COMMENT ON COLUMN system_sms_channel.update_time IS '更新时间';
COMMENT ON COLUMN system_sms_channel.deleted IS '是否删除';
COMMENT ON TABLE system_sms_channel IS '短信渠道';

-- ----------------------------
-- Records of system_sms_channel
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_sms_channel_seq
    START WITH 8;
-- ----------------------------
-- Table structure for system_sms_code
-- ----------------------------
CREATE TABLE system_sms_code (
    id number  NOT NULL,
    mobile varchar2(11 char)  NULL,
    code varchar2(6 char)  NULL,
    create_ip varchar2(15 char)  NULL,
    scene smallint  NOT NULL,
    today_index smallint  NOT NULL,
    used smallint  NOT NULL,
    used_time date DEFAULT NULL NULL,
    used_ip varchar2(255 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_sms_code ADD CONSTRAINT pk_system_sms_code PRIMARY KEY (id);

CREATE INDEX idx_system_sms_code_01 ON system_sms_code (mobile);

COMMENT ON COLUMN system_sms_code.id IS '编号';
COMMENT ON COLUMN system_sms_code.mobile IS '手机号';
COMMENT ON COLUMN system_sms_code.code IS '验证码';
COMMENT ON COLUMN system_sms_code.create_ip IS '创建 IP';
COMMENT ON COLUMN system_sms_code.scene IS '发送场景';
COMMENT ON COLUMN system_sms_code.today_index IS '今日发送的第几条';
COMMENT ON COLUMN system_sms_code.used IS '是否使用';
COMMENT ON COLUMN system_sms_code.used_time IS '使用时间';
COMMENT ON COLUMN system_sms_code.used_ip IS '使用 IP';
COMMENT ON COLUMN system_sms_code.creator IS '创建者';
COMMENT ON COLUMN system_sms_code.create_time IS '创建时间';
COMMENT ON COLUMN system_sms_code.updater IS '更新者';
COMMENT ON COLUMN system_sms_code.update_time IS '更新时间';
COMMENT ON COLUMN system_sms_code.deleted IS '是否删除';
COMMENT ON COLUMN system_sms_code.tenant_id IS '租户编号';
COMMENT ON TABLE system_sms_code IS '手机验证码';

CREATE SEQUENCE system_sms_code_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_sms_log
-- ----------------------------
CREATE TABLE system_sms_log (
    id number  NOT NULL,
    channel_id number  NOT NULL,
    channel_code varchar2(63 char)  NULL,
    template_id number  NOT NULL,
    template_code varchar2(63 char)  NULL,
    template_type smallint  NOT NULL,
    template_content clob  NULL,
    template_params clob  NULL,
    api_template_id varchar2(63 char)  NULL,
    mobile varchar2(11 char)  NULL,
    user_id number DEFAULT NULL NULL,
    user_type smallint DEFAULT NULL NULL,
    send_status smallint DEFAULT 0 NOT NULL,
    send_time date DEFAULT NULL NULL,
    api_send_code varchar2(63 char) DEFAULT NULL NULL,
    api_send_msg varchar2(255 char) DEFAULT NULL NULL,
    api_request_id varchar2(255 char) DEFAULT NULL NULL,
    api_serial_no varchar2(255 char) DEFAULT NULL NULL,
    receive_status smallint DEFAULT 0 NOT NULL,
    receive_time date DEFAULT NULL NULL,
    api_receive_code varchar2(63 char) DEFAULT NULL NULL,
    api_receive_msg varchar2(255 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_sms_log ADD CONSTRAINT pk_system_sms_log PRIMARY KEY (id);

COMMENT ON COLUMN system_sms_log.id IS '编号';
COMMENT ON COLUMN system_sms_log.channel_id IS '短信渠道编号';
COMMENT ON COLUMN system_sms_log.channel_code IS '短信渠道编码';
COMMENT ON COLUMN system_sms_log.template_id IS '模板编号';
COMMENT ON COLUMN system_sms_log.template_code IS '模板编码';
COMMENT ON COLUMN system_sms_log.template_type IS '短信类型';
COMMENT ON COLUMN system_sms_log.template_content IS '短信内容';
COMMENT ON COLUMN system_sms_log.template_params IS '短信参数';
COMMENT ON COLUMN system_sms_log.api_template_id IS '短信 API 的模板编号';
COMMENT ON COLUMN system_sms_log.mobile IS '手机号';
COMMENT ON COLUMN system_sms_log.user_id IS '用户编号';
COMMENT ON COLUMN system_sms_log.user_type IS '用户类型';
COMMENT ON COLUMN system_sms_log.send_status IS '发送状态';
COMMENT ON COLUMN system_sms_log.send_time IS '发送时间';
COMMENT ON COLUMN system_sms_log.api_send_code IS '短信 API 发送结果的编码';
COMMENT ON COLUMN system_sms_log.api_send_msg IS '短信 API 发送失败的提示';
COMMENT ON COLUMN system_sms_log.api_request_id IS '短信 API 发送返回的唯一请求 ID';
COMMENT ON COLUMN system_sms_log.api_serial_no IS '短信 API 发送返回的序号';
COMMENT ON COLUMN system_sms_log.receive_status IS '接收状态';
COMMENT ON COLUMN system_sms_log.receive_time IS '接收时间';
COMMENT ON COLUMN system_sms_log.api_receive_code IS 'API 接收结果的编码';
COMMENT ON COLUMN system_sms_log.api_receive_msg IS 'API 接收结果的说明';
COMMENT ON COLUMN system_sms_log.creator IS '创建者';
COMMENT ON COLUMN system_sms_log.create_time IS '创建时间';
COMMENT ON COLUMN system_sms_log.updater IS '更新者';
COMMENT ON COLUMN system_sms_log.update_time IS '更新时间';
COMMENT ON COLUMN system_sms_log.deleted IS '是否删除';
COMMENT ON TABLE system_sms_log IS '短信日志';

CREATE SEQUENCE system_sms_log_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_sms_template
-- ----------------------------
CREATE TABLE system_sms_template (
    id number  NOT NULL,
    type smallint  NOT NULL,
    status smallint  NOT NULL,
    code varchar2(63 char)  NULL,
    name varchar2(63 char)  NULL,
    content varchar2(255 char)  NULL,
    params varchar2(255 char)  NULL,
    remark varchar2(255 char) DEFAULT NULL NULL,
    api_template_id varchar2(63 char)  NULL,
    channel_id number  NOT NULL,
    channel_code varchar2(63 char)  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_sms_template ADD CONSTRAINT pk_system_sms_template PRIMARY KEY (id);

COMMENT ON COLUMN system_sms_template.id IS '编号';
COMMENT ON COLUMN system_sms_template.type IS '模板类型';
COMMENT ON COLUMN system_sms_template.status IS '开启状态';
COMMENT ON COLUMN system_sms_template.code IS '模板编码';
COMMENT ON COLUMN system_sms_template.name IS '模板名称';
COMMENT ON COLUMN system_sms_template.content IS '模板内容';
COMMENT ON COLUMN system_sms_template.params IS '参数数组';
COMMENT ON COLUMN system_sms_template.remark IS '备注';
COMMENT ON COLUMN system_sms_template.api_template_id IS '短信 API 的模板编号';
COMMENT ON COLUMN system_sms_template.channel_id IS '短信渠道编号';
COMMENT ON COLUMN system_sms_template.channel_code IS '短信渠道编码';
COMMENT ON COLUMN system_sms_template.creator IS '创建者';
COMMENT ON COLUMN system_sms_template.create_time IS '创建时间';
COMMENT ON COLUMN system_sms_template.updater IS '更新者';
COMMENT ON COLUMN system_sms_template.update_time IS '更新时间';
COMMENT ON COLUMN system_sms_template.deleted IS '是否删除';
COMMENT ON TABLE system_sms_template IS '短信模板';

-- ----------------------------
-- Records of system_sms_template
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_sms_template_seq
    START WITH 21;
-- ----------------------------
-- Table structure for system_social_client
-- ----------------------------
CREATE TABLE system_social_client (
    id number  NOT NULL,
    name varchar2(255 char)  NULL,
    social_type smallint  NOT NULL,
    user_type smallint  NOT NULL,
    client_id varchar2(255 char)  NULL,
    client_secret varchar2(255 char)  NULL,
    agent_id varchar2(255 char) DEFAULT NULL NULL,
    public_key clob DEFAULT NULL NULL,
    status smallint  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_social_client ADD CONSTRAINT pk_system_social_client PRIMARY KEY (id);

COMMENT ON COLUMN system_social_client.id IS '编号';
COMMENT ON COLUMN system_social_client.name IS '应用名';
COMMENT ON COLUMN system_social_client.social_type IS '社交平台的类型';
COMMENT ON COLUMN system_social_client.user_type IS '用户类型';
COMMENT ON COLUMN system_social_client.client_id IS '客户端编号';
COMMENT ON COLUMN system_social_client.client_secret IS '客户端密钥';
COMMENT ON COLUMN system_social_client.agent_id IS '代理编号';
COMMENT ON COLUMN system_social_client.public_key IS 'publicKey 公钥';
COMMENT ON COLUMN system_social_client.status IS '状态';
COMMENT ON COLUMN system_social_client.creator IS '创建者';
COMMENT ON COLUMN system_social_client.create_time IS '创建时间';
COMMENT ON COLUMN system_social_client.updater IS '更新者';
COMMENT ON COLUMN system_social_client.update_time IS '更新时间';
COMMENT ON COLUMN system_social_client.deleted IS '是否删除';
COMMENT ON COLUMN system_social_client.tenant_id IS '租户编号';
COMMENT ON TABLE system_social_client IS '社交客户端表';

-- ----------------------------
-- Records of system_social_client
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_social_client_seq
    START WITH 48;
-- ----------------------------
-- Table structure for system_social_user
-- ----------------------------
CREATE TABLE system_social_user (
    id number  NOT NULL,
    type smallint  NOT NULL,
    openid varchar2(32 char)  NULL,
    token varchar2(256 char) DEFAULT NULL NULL,
    raw_token_info clob  NULL,
    nickname varchar2(32 char)  NULL,
    avatar varchar2(255 char) DEFAULT NULL NULL,
    raw_user_info clob  NULL,
    code varchar2(256 char)  NULL,
    state varchar2(256 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_social_user ADD CONSTRAINT pk_system_social_user PRIMARY KEY (id);

CREATE INDEX idx_system_social_user_01 ON system_social_user (type, openid);
CREATE INDEX idx_system_social_user_02 ON system_social_user (type, code, state);

COMMENT ON COLUMN system_social_user.id IS '主键(自增策略)';
COMMENT ON COLUMN system_social_user.type IS '社交平台的类型';
COMMENT ON COLUMN system_social_user.openid IS '社交 openid';
COMMENT ON COLUMN system_social_user.token IS '社交 token';
COMMENT ON COLUMN system_social_user.raw_token_info IS '原始 Token 数据，一般是 JSON 格式';
COMMENT ON COLUMN system_social_user.nickname IS '用户昵称';
COMMENT ON COLUMN system_social_user.avatar IS '用户头像';
COMMENT ON COLUMN system_social_user.raw_user_info IS '原始用户数据，一般是 JSON 格式';
COMMENT ON COLUMN system_social_user.code IS '最后一次的认证 code';
COMMENT ON COLUMN system_social_user.state IS '最后一次的认证 state';
COMMENT ON COLUMN system_social_user.creator IS '创建者';
COMMENT ON COLUMN system_social_user.create_time IS '创建时间';
COMMENT ON COLUMN system_social_user.updater IS '更新者';
COMMENT ON COLUMN system_social_user.update_time IS '更新时间';
COMMENT ON COLUMN system_social_user.deleted IS '是否删除';
COMMENT ON COLUMN system_social_user.tenant_id IS '租户编号';
COMMENT ON TABLE system_social_user IS '社交用户表';

CREATE SEQUENCE system_social_user_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_social_user_bind
-- ----------------------------
CREATE TABLE system_social_user_bind (
    id number  NOT NULL,
    user_id number  NOT NULL,
    user_type smallint  NOT NULL,
    social_type smallint  NOT NULL,
    social_user_id number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_social_user_bind ADD CONSTRAINT pk_system_social_user_bind PRIMARY KEY (id);

CREATE INDEX idx_system_social_user_bind_01 ON system_social_user_bind (user_type, social_user_id);

COMMENT ON COLUMN system_social_user_bind.id IS '主键(自增策略)';
COMMENT ON COLUMN system_social_user_bind.user_id IS '用户编号';
COMMENT ON COLUMN system_social_user_bind.user_type IS '用户类型';
COMMENT ON COLUMN system_social_user_bind.social_type IS '社交平台的类型';
COMMENT ON COLUMN system_social_user_bind.social_user_id IS '社交用户的编号';
COMMENT ON COLUMN system_social_user_bind.creator IS '创建者';
COMMENT ON COLUMN system_social_user_bind.create_time IS '创建时间';
COMMENT ON COLUMN system_social_user_bind.updater IS '更新者';
COMMENT ON COLUMN system_social_user_bind.update_time IS '更新时间';
COMMENT ON COLUMN system_social_user_bind.deleted IS '是否删除';
COMMENT ON COLUMN system_social_user_bind.tenant_id IS '租户编号';
COMMENT ON TABLE system_social_user_bind IS '社交绑定表';

CREATE SEQUENCE system_social_user_bind_seq
    START WITH 1;
-- ----------------------------
-- Table structure for system_tenant
-- ----------------------------
CREATE TABLE system_tenant (
    id number  NOT NULL,
    name varchar2(30 char)  NULL,
    contact_user_id number DEFAULT NULL NULL,
    contact_name varchar2(30 char)  NULL,
    contact_mobile varchar2(500 char) DEFAULT NULL NULL,
    status smallint DEFAULT 0 NOT NULL,
    websites clob DEFAULT '' NULL,
    package_id number  NOT NULL,
    expire_time date  NOT NULL,
    account_count number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_tenant ADD CONSTRAINT pk_system_tenant PRIMARY KEY (id);

COMMENT ON COLUMN system_tenant.id IS '租户编号';
COMMENT ON COLUMN system_tenant.name IS '租户名';
COMMENT ON COLUMN system_tenant.contact_user_id IS '联系人的用户编号';
COMMENT ON COLUMN system_tenant.contact_name IS '联系人';
COMMENT ON COLUMN system_tenant.contact_mobile IS '联系手机';
COMMENT ON COLUMN system_tenant.status IS '租户状态';
COMMENT ON COLUMN system_tenant.websites IS '绑定域名数组';
COMMENT ON COLUMN system_tenant.package_id IS '租户套餐编号';
COMMENT ON COLUMN system_tenant.expire_time IS '过期时间';
COMMENT ON COLUMN system_tenant.account_count IS '账号数量';
COMMENT ON COLUMN system_tenant.creator IS '创建者';
COMMENT ON COLUMN system_tenant.create_time IS '创建时间';
COMMENT ON COLUMN system_tenant.updater IS '更新者';
COMMENT ON COLUMN system_tenant.update_time IS '更新时间';
COMMENT ON COLUMN system_tenant.deleted IS '是否删除';
COMMENT ON TABLE system_tenant IS '租户表';

-- ----------------------------
-- Records of system_tenant
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_tenant_seq
    START WITH 167;
-- ----------------------------
-- Table structure for system_tenant_package
-- ----------------------------
CREATE TABLE system_tenant_package (
    id number  NOT NULL,
    name varchar2(30 char)  NULL,
    status smallint DEFAULT 0 NOT NULL,
    remark varchar2(256 char) DEFAULT '' NULL,
    menu_ids clob  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL
);

ALTER TABLE system_tenant_package ADD CONSTRAINT pk_system_tenant_package PRIMARY KEY (id);

COMMENT ON COLUMN system_tenant_package.id IS '套餐编号';
COMMENT ON COLUMN system_tenant_package.name IS '套餐名';
COMMENT ON COLUMN system_tenant_package.status IS '租户状态（0正常 1停用）';
COMMENT ON COLUMN system_tenant_package.remark IS '备注';
COMMENT ON COLUMN system_tenant_package.menu_ids IS '关联的菜单编号';
COMMENT ON COLUMN system_tenant_package.creator IS '创建者';
COMMENT ON COLUMN system_tenant_package.create_time IS '创建时间';
COMMENT ON COLUMN system_tenant_package.updater IS '更新者';
COMMENT ON COLUMN system_tenant_package.update_time IS '更新时间';
COMMENT ON COLUMN system_tenant_package.deleted IS '是否删除';
COMMENT ON TABLE system_tenant_package IS '租户套餐表';

-- ----------------------------
-- Records of system_tenant_package
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_tenant_package_seq
    START WITH 115;
-- ----------------------------
-- Table structure for system_user_post
-- ----------------------------
CREATE TABLE system_user_post (
    id number  NOT NULL,
    user_id number DEFAULT 0 NOT NULL,
    post_id number DEFAULT 0 NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_user_post ADD CONSTRAINT pk_system_user_post PRIMARY KEY (id);

COMMENT ON COLUMN system_user_post.id IS 'id';
COMMENT ON COLUMN system_user_post.user_id IS '用户ID';
COMMENT ON COLUMN system_user_post.post_id IS '岗位ID';
COMMENT ON COLUMN system_user_post.creator IS '创建者';
COMMENT ON COLUMN system_user_post.create_time IS '创建时间';
COMMENT ON COLUMN system_user_post.updater IS '更新者';
COMMENT ON COLUMN system_user_post.update_time IS '更新时间';
COMMENT ON COLUMN system_user_post.deleted IS '是否删除';
COMMENT ON COLUMN system_user_post.tenant_id IS '租户编号';
COMMENT ON TABLE system_user_post IS '用户岗位表';

-- ----------------------------
-- Records of system_user_post
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_user_post_seq
    START WITH 130;
-- ----------------------------
-- Table structure for system_user_role
-- ----------------------------
CREATE TABLE system_user_role (
    id number  NOT NULL,
    user_id number  NOT NULL,
    role_id number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_user_role ADD CONSTRAINT pk_system_user_role PRIMARY KEY (id);

CREATE INDEX idx_system_user_role_01 ON system_user_role (user_id);

COMMENT ON COLUMN system_user_role.id IS '自增编号';
COMMENT ON COLUMN system_user_role.user_id IS '用户ID';
COMMENT ON COLUMN system_user_role.role_id IS '角色ID';
COMMENT ON COLUMN system_user_role.creator IS '创建者';
COMMENT ON COLUMN system_user_role.create_time IS '创建时间';
COMMENT ON COLUMN system_user_role.updater IS '更新者';
COMMENT ON COLUMN system_user_role.update_time IS '更新时间';
COMMENT ON COLUMN system_user_role.deleted IS '是否删除';
COMMENT ON COLUMN system_user_role.tenant_id IS '租户编号';
COMMENT ON TABLE system_user_role IS '用户和角色关联表';

-- ----------------------------
-- Records of system_user_role
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_user_role_seq
    START WITH 126;
-- ----------------------------
-- Table structure for system_users
-- ----------------------------
CREATE TABLE system_users (
    id number  NOT NULL,
    username varchar2(30 char)  NULL,
    password varchar2(100 char) DEFAULT '' NULL,
    nickname varchar2(30 char)  NULL,
    remark varchar2(500 char) DEFAULT NULL NULL,
    dept_id number DEFAULT NULL NULL,
    post_ids varchar2(255 char) DEFAULT NULL NULL,
    email varchar2(50 char) DEFAULT '' NULL,
    mobile varchar2(11 char) DEFAULT '' NULL,
    sex smallint DEFAULT 0 NULL,
    avatar varchar2(512 char) DEFAULT '' NULL,
    status smallint DEFAULT 0 NOT NULL,
    login_ip varchar2(50 char) DEFAULT '' NULL,
    login_date date DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE system_users ADD CONSTRAINT pk_system_users PRIMARY KEY (id);

CREATE INDEX idx_system_users_01 ON system_users (username);
CREATE INDEX idx_system_users_02 ON system_users (mobile);
CREATE INDEX idx_system_users_03 ON system_users (email);
CREATE INDEX idx_system_users_04 ON system_users (dept_id);

COMMENT ON COLUMN system_users.id IS '用户ID';
COMMENT ON COLUMN system_users.username IS '用户账号';
COMMENT ON COLUMN system_users.password IS '密码';
COMMENT ON COLUMN system_users.nickname IS '用户昵称';
COMMENT ON COLUMN system_users.remark IS '备注';
COMMENT ON COLUMN system_users.dept_id IS '部门ID';
COMMENT ON COLUMN system_users.post_ids IS '岗位编号数组';
COMMENT ON COLUMN system_users.email IS '用户邮箱';
COMMENT ON COLUMN system_users.mobile IS '手机号码';
COMMENT ON COLUMN system_users.sex IS '用户性别';
COMMENT ON COLUMN system_users.avatar IS '头像地址';
COMMENT ON COLUMN system_users.status IS '帐号状态（0正常 1停用）';
COMMENT ON COLUMN system_users.login_ip IS '最后登录IP';
COMMENT ON COLUMN system_users.login_date IS '最后登录时间';
COMMENT ON COLUMN system_users.creator IS '创建者';
COMMENT ON COLUMN system_users.create_time IS '创建时间';
COMMENT ON COLUMN system_users.updater IS '更新者';
COMMENT ON COLUMN system_users.update_time IS '更新时间';
COMMENT ON COLUMN system_users.deleted IS '是否删除';
COMMENT ON COLUMN system_users.tenant_id IS '租户编号';
COMMENT ON TABLE system_users IS '用户信息表';

-- ----------------------------
-- Records of system_users
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE system_users_seq
    START WITH 284;
-- ----------------------------
-- Table structure for yudao_demo01_contact
-- ----------------------------
CREATE TABLE yudao_demo01_contact (
    id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    sex smallint  NOT NULL,
    birthday date  NOT NULL,
    description varchar2(255 char)  NULL,
    avatar varchar2(512 char) DEFAULT NULL NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE yudao_demo01_contact ADD CONSTRAINT pk_yudao_demo01_contact PRIMARY KEY (id);

COMMENT ON COLUMN yudao_demo01_contact.id IS '编号';
COMMENT ON COLUMN yudao_demo01_contact.name IS '名字';
COMMENT ON COLUMN yudao_demo01_contact.sex IS '性别';
COMMENT ON COLUMN yudao_demo01_contact.birthday IS '出生年';
COMMENT ON COLUMN yudao_demo01_contact.description IS '简介';
COMMENT ON COLUMN yudao_demo01_contact.avatar IS '头像';
COMMENT ON COLUMN yudao_demo01_contact.creator IS '创建者';
COMMENT ON COLUMN yudao_demo01_contact.create_time IS '创建时间';
COMMENT ON COLUMN yudao_demo01_contact.updater IS '更新者';
COMMENT ON COLUMN yudao_demo01_contact.update_time IS '更新时间';
COMMENT ON COLUMN yudao_demo01_contact.deleted IS '是否删除';
COMMENT ON COLUMN yudao_demo01_contact.tenant_id IS '租户编号';
COMMENT ON TABLE yudao_demo01_contact IS '示例联系人表';

-- ----------------------------
-- Records of yudao_demo01_contact
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE yudao_demo01_contact_seq
    START WITH 2;
-- ----------------------------
-- Table structure for yudao_demo02_category
-- ----------------------------
CREATE TABLE yudao_demo02_category (
    id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    parent_id number  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE yudao_demo02_category ADD CONSTRAINT pk_yudao_demo02_category PRIMARY KEY (id);

COMMENT ON COLUMN yudao_demo02_category.id IS '编号';
COMMENT ON COLUMN yudao_demo02_category.name IS '名字';
COMMENT ON COLUMN yudao_demo02_category.parent_id IS '父级编号';
COMMENT ON COLUMN yudao_demo02_category.creator IS '创建者';
COMMENT ON COLUMN yudao_demo02_category.create_time IS '创建时间';
COMMENT ON COLUMN yudao_demo02_category.updater IS '更新者';
COMMENT ON COLUMN yudao_demo02_category.update_time IS '更新时间';
COMMENT ON COLUMN yudao_demo02_category.deleted IS '是否删除';
COMMENT ON COLUMN yudao_demo02_category.tenant_id IS '租户编号';
COMMENT ON TABLE yudao_demo02_category IS '示例分类表';

-- ----------------------------
-- Records of yudao_demo02_category
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE yudao_demo02_category_seq
    START WITH 8;
-- ----------------------------
-- Table structure for yudao_demo03_course
-- ----------------------------
CREATE TABLE yudao_demo03_course (
    id number  NOT NULL,
    student_id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    score smallint  NOT NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE yudao_demo03_course ADD CONSTRAINT pk_yudao_demo03_course PRIMARY KEY (id);

COMMENT ON COLUMN yudao_demo03_course.id IS '编号';
COMMENT ON COLUMN yudao_demo03_course.student_id IS '学生编号';
COMMENT ON COLUMN yudao_demo03_course.name IS '名字';
COMMENT ON COLUMN yudao_demo03_course.score IS '分数';
COMMENT ON COLUMN yudao_demo03_course.creator IS '创建者';
COMMENT ON COLUMN yudao_demo03_course.create_time IS '创建时间';
COMMENT ON COLUMN yudao_demo03_course.updater IS '更新者';
COMMENT ON COLUMN yudao_demo03_course.update_time IS '更新时间';
COMMENT ON COLUMN yudao_demo03_course.deleted IS '是否删除';
COMMENT ON COLUMN yudao_demo03_course.tenant_id IS '租户编号';
COMMENT ON TABLE yudao_demo03_course IS '学生课程表';

-- ----------------------------
-- Records of yudao_demo03_course
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE yudao_demo03_course_seq
    START WITH 21;
-- ----------------------------
-- Table structure for yudao_demo03_grade
-- ----------------------------
CREATE TABLE yudao_demo03_grade (
    id number  NOT NULL,
    student_id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    teacher varchar2(255 char)  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE yudao_demo03_grade ADD CONSTRAINT pk_yudao_demo03_grade PRIMARY KEY (id);

COMMENT ON COLUMN yudao_demo03_grade.id IS '编号';
COMMENT ON COLUMN yudao_demo03_grade.student_id IS '学生编号';
COMMENT ON COLUMN yudao_demo03_grade.name IS '名字';
COMMENT ON COLUMN yudao_demo03_grade.teacher IS '班主任';
COMMENT ON COLUMN yudao_demo03_grade.creator IS '创建者';
COMMENT ON COLUMN yudao_demo03_grade.create_time IS '创建时间';
COMMENT ON COLUMN yudao_demo03_grade.updater IS '更新者';
COMMENT ON COLUMN yudao_demo03_grade.update_time IS '更新时间';
COMMENT ON COLUMN yudao_demo03_grade.deleted IS '是否删除';
COMMENT ON COLUMN yudao_demo03_grade.tenant_id IS '租户编号';
COMMENT ON TABLE yudao_demo03_grade IS '学生班级表';

-- ----------------------------
-- Records of yudao_demo03_grade
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE yudao_demo03_grade_seq
    START WITH 10;
-- ----------------------------
-- Table structure for yudao_demo03_student
-- ----------------------------
CREATE TABLE yudao_demo03_student (
    id number  NOT NULL,
    name varchar2(100 char) DEFAULT '' NULL,
    sex smallint  NOT NULL,
    birthday date  NOT NULL,
    description varchar2(255 char)  NULL,
    creator varchar2(64 char) DEFAULT '' NULL,
    create_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater varchar2(64 char) DEFAULT '' NULL,
    update_time date DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted number(1,0) DEFAULT 0 NOT NULL,
    tenant_id number DEFAULT 0 NOT NULL
);

ALTER TABLE yudao_demo03_student ADD CONSTRAINT pk_yudao_demo03_student PRIMARY KEY (id);

COMMENT ON COLUMN yudao_demo03_student.id IS '编号';
COMMENT ON COLUMN yudao_demo03_student.name IS '名字';
COMMENT ON COLUMN yudao_demo03_student.sex IS '性别';
COMMENT ON COLUMN yudao_demo03_student.birthday IS '出生日期';
COMMENT ON COLUMN yudao_demo03_student.description IS '简介';
COMMENT ON COLUMN yudao_demo03_student.creator IS '创建者';
COMMENT ON COLUMN yudao_demo03_student.create_time IS '创建时间';
COMMENT ON COLUMN yudao_demo03_student.updater IS '更新者';
COMMENT ON COLUMN yudao_demo03_student.update_time IS '更新时间';
COMMENT ON COLUMN yudao_demo03_student.deleted IS '是否删除';
COMMENT ON COLUMN yudao_demo03_student.tenant_id IS '租户编号';
COMMENT ON TABLE yudao_demo03_student IS '学生表';

-- ----------------------------
-- Records of yudao_demo03_student
-- ----------------------------
-- @formatter:off
COMMIT;
-- @formatter:on

CREATE SEQUENCE yudao_demo03_student_seq
    START WITH 10;
