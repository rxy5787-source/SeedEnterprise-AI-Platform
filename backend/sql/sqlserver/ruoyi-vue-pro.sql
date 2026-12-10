-- MIT upstream structure export; demo rows omitted.
/*
 Yudao Database Transfer Tool

 Source Server Type    : MySQL

 Target Server Type    : Microsoft SQL Server

 Date: 2026-12-05 06:27:12
*/


-- ----------------------------
-- Table structure for dual
-- ----------------------------
DROP TABLE IF EXISTS dual
GO
CREATE TABLE dual
(
  id int
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据库连接的表',
    'SCHEMA', N'dbo',
    'TABLE', N'dual'
GO

-- ----------------------------
-- Records of dual
-- ----------------------------
-- @formatter:off
-- @formatter:on

-- ----------------------------
-- Table structure for infra_api_access_log
-- ----------------------------
DROP TABLE IF EXISTS infra_api_access_log
GO
CREATE TABLE infra_api_access_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    trace_id nvarchar(128) DEFAULT N'' NOT NULL,
    user_id bigint DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    application_name nvarchar(100)  NOT NULL,
    request_method nvarchar(32) DEFAULT N'' NOT NULL,
    request_url nvarchar(510) DEFAULT N'' NOT NULL,
    request_params nvarchar(max)  NULL,
    response_body nvarchar(max)  NULL,
    user_ip nvarchar(100)  NOT NULL,
    user_agent nvarchar(1024)  NOT NULL,
    operate_module nvarchar(100) DEFAULT NULL NULL,
    operate_name nvarchar(100) DEFAULT NULL NULL,
    operate_type smallint DEFAULT 0 NULL,
    begin_time datetime2  NOT NULL,
    end_time datetime2  NOT NULL,
    duration int  NOT NULL,
    result_code int DEFAULT 0 NOT NULL,
    result_msg nvarchar(1024) DEFAULT N'' NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_api_access_log_01 ON infra_api_access_log (create_time)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'日志主键',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'链路追踪编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'trace_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'application_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求方法名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'request_method'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求地址',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'request_url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求参数',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'request_params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'响应结果',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'response_body'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'user_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'浏览器 UA',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'user_agent'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作模块',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'operate_module'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'operate_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作分类',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'operate_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'开始请求时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'begin_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'结束请求时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'end_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'执行时长',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'duration'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'结果码',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'result_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'结果提示',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'result_msg'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'API 访问日志表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_access_log'
GO
-- ----------------------------
-- Table structure for infra_api_error_log
-- ----------------------------
DROP TABLE IF EXISTS infra_api_error_log
GO
CREATE TABLE infra_api_error_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    trace_id nvarchar(128)  NOT NULL,
    user_id bigint DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    application_name nvarchar(100)  NOT NULL,
    request_method nvarchar(32)  NOT NULL,
    request_url nvarchar(510)  NOT NULL,
    request_params nvarchar(max)  NOT NULL,
    user_ip nvarchar(100)  NOT NULL,
    user_agent nvarchar(1024)  NOT NULL,
    exception_time datetime2  NOT NULL,
    exception_name nvarchar(256) DEFAULT N'' NOT NULL,
    exception_message nvarchar(max)  NOT NULL,
    exception_root_cause_message nvarchar(max)  NOT NULL,
    exception_stack_trace nvarchar(max)  NOT NULL,
    exception_class_name nvarchar(1024)  NOT NULL,
    exception_file_name nvarchar(1024)  NOT NULL,
    exception_method_name nvarchar(1024)  NOT NULL,
    exception_line_number int  NOT NULL,
    process_status smallint  NOT NULL,
    process_time datetime2 DEFAULT NULL NULL,
    process_user_id int DEFAULT 0 NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_api_error_log_01 ON infra_api_error_log (create_time)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'链路追踪编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'trace_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'application_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求方法名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'request_method'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求地址',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'request_url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求参数',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'request_params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'user_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'浏览器 UA',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'user_agent'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常发生时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常导致的消息',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_message'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常导致的根消息',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_root_cause_message'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常的栈轨迹',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_stack_trace'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常发生的类全名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_class_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常发生的类文件',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_file_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常发生的方法名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_method_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'异常发生的方法所在行',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'exception_line_number'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理状态',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'process_status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'process_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'process_user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'系统异常日志',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_api_error_log'
GO
-- ----------------------------
-- Table structure for infra_codegen_column
-- ----------------------------
DROP TABLE IF EXISTS infra_codegen_column
GO
CREATE TABLE infra_codegen_column (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    table_id bigint  NOT NULL,
    column_name nvarchar(400)  NOT NULL,
    data_type nvarchar(200)  NOT NULL,
    column_comment nvarchar(1000)  NOT NULL,
    nullable bit  NOT NULL,
    primary_key bit  NOT NULL,
    ordinal_position int  NOT NULL,
    java_type nvarchar(64)  NOT NULL,
    java_field nvarchar(128)  NOT NULL,
    dict_type nvarchar(400) DEFAULT N'' NULL,
    example nvarchar(128) DEFAULT NULL NULL,
    create_operation bit  NOT NULL,
    update_operation bit  NOT NULL,
    list_operation bit  NOT NULL,
    list_operation_condition nvarchar(64) DEFAULT N'=' NOT NULL,
    list_operation_result bit  NOT NULL,
    html_type nvarchar(64)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_codegen_column_01 ON infra_codegen_column (table_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'表编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'table_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字段名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'column_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字段类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'data_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字段描述',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'column_comment'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否允许为空',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'nullable'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否主键',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'primary_key'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'排序',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'ordinal_position'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'Java 属性类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'java_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'Java 属性名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'java_field'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'dict_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据示例',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'example'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否为 Create 创建操作的字段',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'create_operation'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否为 Update 更新操作的字段',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'update_operation'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否为 List 查询操作的字段',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'list_operation'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'List 查询操作的条件类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'list_operation_condition'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否为 List 查询操作的返回字段',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'list_operation_result'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'显示类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'html_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'代码生成表字段定义',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_column'
GO
-- ----------------------------
-- Table structure for infra_codegen_table
-- ----------------------------
DROP TABLE IF EXISTS infra_codegen_table
GO
CREATE TABLE infra_codegen_table (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    data_source_config_id bigint  NOT NULL,
    scene smallint DEFAULT 1 NOT NULL,
    table_name nvarchar(400) DEFAULT N'' NOT NULL,
    table_comment nvarchar(1000) DEFAULT N'' NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    module_name nvarchar(60)  NOT NULL,
    business_name nvarchar(60)  NOT NULL,
    class_name nvarchar(200) DEFAULT N'' NOT NULL,
    class_comment nvarchar(100)  NOT NULL,
    author nvarchar(100)  NOT NULL,
    template_type smallint DEFAULT 1 NOT NULL,
    front_type smallint  NOT NULL,
    parent_menu_id bigint DEFAULT NULL NULL,
    master_table_id bigint DEFAULT NULL NULL,
    sub_join_column_id bigint DEFAULT NULL NULL,
    sub_join_many bit DEFAULT NULL NULL,
    tree_parent_column_id bigint DEFAULT NULL NULL,
    tree_name_column_id bigint DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据源配置的编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'data_source_config_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'生成场景',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'scene'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'表名称',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'table_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'表描述',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'table_comment'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模块名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'module_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'业务名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'business_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'类名称',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'class_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'类描述',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'class_comment'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'作者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'author'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'template_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'前端类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'front_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'父菜单编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'parent_menu_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主表的编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'master_table_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'子表关联主表的字段编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'sub_join_column_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主表与子表是否一对多',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'sub_join_many'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'树表的父字段编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'tree_parent_column_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'树表的名字字段编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'tree_name_column_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'代码生成表定义',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_codegen_table'
GO
-- ----------------------------
-- Table structure for infra_config
-- ----------------------------
DROP TABLE IF EXISTS infra_config
GO
CREATE TABLE infra_config (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    category nvarchar(100)  NOT NULL,
    type smallint  NOT NULL,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    config_key nvarchar(200) DEFAULT N'' NOT NULL,
    value nvarchar(1000) DEFAULT N'' NOT NULL,
    visible bit  NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_config_01 ON infra_config (config_key)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数主键',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数分组',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'category'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数名称',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数键名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'config_key'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数键值',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'value'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否可见',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'visible'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数配置表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_config'
GO

-- ----------------------------
-- Records of infra_config
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT infra_config ON
GO
SET IDENTITY_INSERT infra_config OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for infra_data_source_config
-- ----------------------------
DROP TABLE IF EXISTS infra_data_source_config
GO
CREATE TABLE infra_data_source_config (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    url nvarchar(2048)  NOT NULL,
    username nvarchar(510)  NOT NULL,
    password nvarchar(510) DEFAULT N'' NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主键编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数名称',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据源连接',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'username'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'密码',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'password'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据源配置表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_data_source_config'
GO
-- ----------------------------
-- Table structure for infra_file
-- ----------------------------
DROP TABLE IF EXISTS infra_file
GO
CREATE TABLE infra_file (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    config_id bigint DEFAULT NULL NULL,
    name nvarchar(512) DEFAULT NULL NULL,
    path nvarchar(1024)  NOT NULL,
    url nvarchar(2048)  NOT NULL,
    type nvarchar(256) DEFAULT NULL NULL,
    size int  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'配置编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'config_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件路径',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'path'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件 URL',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件类型',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件大小',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'size'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file'
GO
-- ----------------------------
-- Table structure for infra_file_config
-- ----------------------------
DROP TABLE IF EXISTS infra_file_config
GO
CREATE TABLE infra_file_config (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(126)  NOT NULL,
    storage smallint  NOT NULL,
    remark nvarchar(510) DEFAULT NULL NULL,
    master bit  NOT NULL,
    config nvarchar(max)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'配置名',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'存储器',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'storage'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否为主配置',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'master'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'存储配置',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'config'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件配置表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_config'
GO

-- ----------------------------
-- Records of infra_file_config
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT infra_file_config ON
GO
SET IDENTITY_INSERT infra_file_config OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for infra_file_content
-- ----------------------------
DROP TABLE IF EXISTS infra_file_content
GO
CREATE TABLE infra_file_content (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    config_id bigint  NOT NULL,
    path nvarchar(1024)  NOT NULL,
    content varbinary(max)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_file_content_01 ON infra_file_content (config_id, path)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'配置编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'config_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件路径',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'path'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件内容',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'文件表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_file_content'
GO
-- ----------------------------
-- Table structure for infra_job
-- ----------------------------
DROP TABLE IF EXISTS infra_job
GO
CREATE TABLE infra_job (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(64)  NOT NULL,
    status smallint  NOT NULL,
    handler_name nvarchar(128)  NOT NULL,
    handler_param nvarchar(510) DEFAULT NULL NULL,
    cron_expression nvarchar(64)  NOT NULL,
    retry_count int DEFAULT 0 NOT NULL,
    retry_interval int DEFAULT 0 NOT NULL,
    monitor_timeout int DEFAULT 0 NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'任务编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'任务名称',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'任务状态',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理器的名字',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'handler_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理器的参数',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'handler_param'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'CRON 表达式',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'cron_expression'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'重试次数',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'retry_count'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'重试间隔',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'retry_interval'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'监控超时时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'monitor_timeout'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'定时任务表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job'
GO

-- ----------------------------
-- Records of infra_job
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT infra_job ON
GO
SET IDENTITY_INSERT infra_job OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for infra_job_log
-- ----------------------------
DROP TABLE IF EXISTS infra_job_log
GO
CREATE TABLE infra_job_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    job_id bigint  NOT NULL,
    handler_name nvarchar(128)  NOT NULL,
    handler_param nvarchar(510) DEFAULT NULL NULL,
    execute_index smallint DEFAULT 1 NOT NULL,
    begin_time datetime2  NOT NULL,
    end_time datetime2 DEFAULT NULL NULL,
    duration int DEFAULT NULL NULL,
    status smallint  NOT NULL,
    result nvarchar(max) DEFAULT N'' NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_infra_job_log_01 ON infra_job_log (job_id)
GO
CREATE INDEX idx_infra_job_log_02 ON infra_job_log (create_time)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'日志编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'任务编号',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'job_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理器的名字',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'handler_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'处理器的参数',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'handler_param'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'第几次执行',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'execute_index'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'开始执行时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'begin_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'结束执行时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'end_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'执行时长',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'duration'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'任务状态',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'结果数据',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'result'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'定时任务日志表',
    'SCHEMA', N'dbo',
    'TABLE', N'infra_job_log'
GO
-- ----------------------------
-- Table structure for system_dept
-- ----------------------------
DROP TABLE IF EXISTS system_dept
GO
CREATE TABLE system_dept (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(60) DEFAULT N'' NOT NULL,
    parent_id bigint DEFAULT 0 NOT NULL,
    sort int DEFAULT 0 NOT NULL,
    leader_user_id bigint DEFAULT NULL NULL,
    phone nvarchar(22) DEFAULT NULL NULL,
    email nvarchar(100) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'部门id',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'部门名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'父部门id',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'parent_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'显示顺序',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'sort'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'负责人',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'leader_user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'联系电话',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'phone'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮箱',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'email'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'部门状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'部门表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dept'
GO

-- ----------------------------
-- Records of system_dept
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_dept ON
GO
SET IDENTITY_INSERT system_dept OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_dict_data
-- ----------------------------
DROP TABLE IF EXISTS system_dict_data
GO
CREATE TABLE system_dict_data (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    sort int DEFAULT 0 NOT NULL,
    label nvarchar(200) DEFAULT N'' NOT NULL,
    value nvarchar(200) DEFAULT N'' NOT NULL,
    dict_type nvarchar(200) DEFAULT N'' NOT NULL,
    status smallint DEFAULT 0 NOT NULL,
    color_type nvarchar(200) DEFAULT N'' NULL,
    css_class nvarchar(200) DEFAULT N'' NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典排序',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'sort'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典标签',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'label'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典键值',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'value'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'dict_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'颜色类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'color_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'css 样式',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'css_class'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典数据表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_data'
GO

-- ----------------------------
-- Records of system_dict_data
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_dict_data ON
GO
SET IDENTITY_INSERT system_dict_data OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_dict_type
-- ----------------------------
DROP TABLE IF EXISTS system_dict_type
GO
CREATE TABLE system_dict_type (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    type nvarchar(200) DEFAULT N'' NOT NULL,
    status smallint DEFAULT 0 NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    deleted_time datetime2 DEFAULT NULL NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典主键',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'删除时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type',
    'COLUMN', N'deleted_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'字典类型表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_dict_type'
GO

-- ----------------------------
-- Records of system_dict_type
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_dict_type ON
GO
SET IDENTITY_INSERT system_dict_type OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_login_log
-- ----------------------------
DROP TABLE IF EXISTS system_login_log
GO
CREATE TABLE system_login_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    log_type bigint  NOT NULL,
    trace_id nvarchar(128) DEFAULT N'' NOT NULL,
    user_id bigint DEFAULT 0 NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    username nvarchar(100) DEFAULT N'' NOT NULL,
    result smallint  NOT NULL,
    user_ip nvarchar(100)  NOT NULL,
    user_agent nvarchar(1024)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_login_log_01 ON system_login_log (username)
GO
CREATE INDEX idx_system_login_log_02 ON system_login_log (create_time)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'访问ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'日志类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'log_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'链路追踪编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'trace_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户账号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'username'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'登陆结果',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'result'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'user_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'浏览器 UA',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'user_agent'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'系统访问记录',
    'SCHEMA', N'dbo',
    'TABLE', N'system_login_log'
GO
-- ----------------------------
-- Table structure for system_mail_account
-- ----------------------------
DROP TABLE IF EXISTS system_mail_account
GO
CREATE TABLE system_mail_account (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    mail nvarchar(510)  NOT NULL,
    username nvarchar(510)  NOT NULL,
    password nvarchar(510)  NOT NULL,
    host nvarchar(510)  NOT NULL,
    port int  NOT NULL,
    ssl_enable bit DEFAULT 0 NOT NULL,
    starttls_enable bit DEFAULT 0 NOT NULL,
    timeout int DEFAULT 0 NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主键',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮箱',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'mail'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'username'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'密码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'password'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'SMTP 服务器域名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'host'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'SMTP 服务器端口',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'port'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否开启 SSL',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'ssl_enable'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否开启 STARTTLS',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'starttls_enable'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'SMTP读取超时，毫秒，0表示不限制',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'timeout'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮箱账号表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_account'
GO

-- ----------------------------
-- Records of system_mail_account
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_mail_account ON
GO
SET IDENTITY_INSERT system_mail_account OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_mail_log
-- ----------------------------
DROP TABLE IF EXISTS system_mail_log
GO
CREATE TABLE system_mail_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint DEFAULT NULL NULL,
    user_type smallint DEFAULT NULL NULL,
    to_mails nvarchar(2048)  NOT NULL,
    cc_mails nvarchar(2048) DEFAULT NULL NULL,
    bcc_mails nvarchar(2048) DEFAULT NULL NULL,
    account_id bigint  NOT NULL,
    from_mail nvarchar(510)  NOT NULL,
    template_id bigint  NOT NULL,
    template_code nvarchar(126)  NOT NULL,
    template_nickname nvarchar(510) DEFAULT NULL NULL,
    template_title nvarchar(510)  NOT NULL,
    template_content nvarchar(max)  NOT NULL,
    template_params nvarchar(510)  NOT NULL,
    send_status smallint DEFAULT 0 NOT NULL,
    send_time datetime2 DEFAULT NULL NULL,
    send_message_id nvarchar(510) DEFAULT NULL NULL,
    send_exception nvarchar(max) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'接收邮箱地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'to_mails'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'抄送邮箱地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'cc_mails'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'密送邮箱地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'bcc_mails'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮箱账号编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'account_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送邮箱地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'from_mail'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版发送人名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮件标题',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_title'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮件内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮件参数',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'template_params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'send_status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'send_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送返回的消息 ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'send_message_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送异常',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'send_exception'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮件日志表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_log'
GO
-- ----------------------------
-- Table structure for system_mail_template
-- ----------------------------
DROP TABLE IF EXISTS system_mail_template
GO
CREATE TABLE system_mail_template (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(126)  NOT NULL,
    code nvarchar(126)  NOT NULL,
    account_id bigint  NOT NULL,
    nickname nvarchar(510) DEFAULT NULL NULL,
    title nvarchar(510)  NOT NULL,
    content nvarchar(max)  NOT NULL,
    params nvarchar(510)  NOT NULL,
    status smallint  NOT NULL,
    remark nvarchar(510) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送的邮箱账号编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'account_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送人名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板标题',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'title'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数数组',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'开启状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'邮件模版表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_mail_template'
GO

-- ----------------------------
-- Records of system_mail_template
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_mail_template ON
GO
SET IDENTITY_INSERT system_mail_template OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_menu
-- ----------------------------
DROP TABLE IF EXISTS system_menu
GO
CREATE TABLE system_menu (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(100)  NOT NULL,
    permission nvarchar(200) DEFAULT N'' NOT NULL,
    type smallint  NOT NULL,
    sort int DEFAULT 0 NOT NULL,
    parent_id bigint DEFAULT 0 NOT NULL,
    path nvarchar(400) DEFAULT N'' NULL,
    icon nvarchar(200) DEFAULT N'#' NULL,
    component nvarchar(510) DEFAULT NULL NULL,
    component_name nvarchar(510) DEFAULT NULL NULL,
    status smallint DEFAULT 0 NOT NULL,
    visible bit DEFAULT 1 NOT NULL,
    keep_alive bit DEFAULT 1 NOT NULL,
    always_show bit DEFAULT 1 NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'权限标识',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'permission'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'显示顺序',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'sort'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'父菜单ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'parent_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'路由地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'path'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单图标',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'icon'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'组件路径',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'component'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'组件名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'component_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否可见',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'visible'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否缓存',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'keep_alive'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否总是显示',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'always_show'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单权限表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_menu'
GO

-- ----------------------------
-- Records of system_menu
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_menu ON
GO
SET IDENTITY_INSERT system_menu OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_notice
-- ----------------------------
DROP TABLE IF EXISTS system_notice
GO
CREATE TABLE system_notice (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    title nvarchar(100)  NOT NULL,
    content nvarchar(max)  NOT NULL,
    type smallint  NOT NULL,
    status smallint DEFAULT 0 NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'公告ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'公告标题',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'title'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'公告内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'公告类型（1通知 2公告）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'公告状态（0正常 1关闭）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'通知公告表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notice'
GO

-- ----------------------------
-- Records of system_notice
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_notice ON
GO
SET IDENTITY_INSERT system_notice OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_notify_message
-- ----------------------------
DROP TABLE IF EXISTS system_notify_message
GO
CREATE TABLE system_notify_message (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    user_type smallint  NOT NULL,
    template_id bigint  NOT NULL,
    template_code nvarchar(128)  NOT NULL,
    template_nickname nvarchar(126)  NOT NULL,
    template_content nvarchar(2048)  NOT NULL,
    template_type int  NOT NULL,
    template_params nvarchar(510)  NOT NULL,
    read_status bit  NOT NULL,
    read_time datetime2 DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_notify_message_01 ON system_notify_message (user_id, user_type, read_status)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户id',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版发送人名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版参数',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'template_params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否已读',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'read_status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'阅读时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'read_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'站内信消息表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_message'
GO

-- ----------------------------
-- Records of system_notify_message
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_notify_message ON
GO
SET IDENTITY_INSERT system_notify_message OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_notify_template
-- ----------------------------
DROP TABLE IF EXISTS system_notify_template
GO
CREATE TABLE system_notify_template (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(126)  NOT NULL,
    code nvarchar(128)  NOT NULL,
    nickname nvarchar(510)  NOT NULL,
    content nvarchar(2048)  NOT NULL,
    type smallint  NOT NULL,
    params nvarchar(510) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    remark nvarchar(510) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主键',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送人名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模版内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数数组',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'站内信模板表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_notify_template'
GO
-- ----------------------------
-- Table structure for system_oauth2_access_token
-- ----------------------------
DROP TABLE IF EXISTS system_oauth2_access_token
GO
CREATE TABLE system_oauth2_access_token (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    user_type smallint  NOT NULL,
    user_info nvarchar(1024)  NOT NULL,
    access_token nvarchar(510)  NOT NULL,
    refresh_token nvarchar(64)  NOT NULL,
    client_id nvarchar(510)  NOT NULL,
    scopes nvarchar(510) DEFAULT NULL NULL,
    expires_time datetime2  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_oauth2_access_token_01 ON system_oauth2_access_token (access_token)
GO
CREATE INDEX idx_system_oauth2_access_token_02 ON system_oauth2_access_token (refresh_token)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户信息',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'user_info'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'访问令牌',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'access_token'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'刷新令牌',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'refresh_token'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'scopes'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'过期时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'expires_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'OAuth2 访问令牌',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_access_token'
GO
-- ----------------------------
-- Table structure for system_oauth2_approve
-- ----------------------------
DROP TABLE IF EXISTS system_oauth2_approve
GO
CREATE TABLE system_oauth2_approve (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    user_type smallint  NOT NULL,
    client_id nvarchar(510)  NOT NULL,
    scope nvarchar(510) DEFAULT N'' NOT NULL,
    approved bit DEFAULT 0 NOT NULL,
    expires_time datetime2  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_oauth2_approve_01 ON system_oauth2_approve (user_id, user_type, client_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'scope'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否接受',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'approved'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'过期时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'expires_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'OAuth2 批准表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_approve'
GO
-- ----------------------------
-- Table structure for system_oauth2_client
-- ----------------------------
DROP TABLE IF EXISTS system_oauth2_client
GO
CREATE TABLE system_oauth2_client (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    client_id nvarchar(510)  NOT NULL,
    secret nvarchar(510)  NOT NULL,
    name nvarchar(510)  NOT NULL,
    logo nvarchar(510)  NOT NULL,
    description nvarchar(510) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    access_token_validity_seconds int  NOT NULL,
    refresh_token_validity_seconds int  NOT NULL,
    redirect_uris nvarchar(510)  NOT NULL,
    authorized_grant_types nvarchar(510)  NOT NULL,
    scopes nvarchar(510) DEFAULT NULL NULL,
    auto_approve_scopes nvarchar(510) DEFAULT NULL NULL,
    authorities nvarchar(510) DEFAULT NULL NULL,
    resource_ids nvarchar(510) DEFAULT NULL NULL,
    additional_information nvarchar(max) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_oauth2_client_01 ON system_oauth2_client (client_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端密钥',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'secret'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用图标',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'logo'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用描述',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'description'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'访问令牌的有效期',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'access_token_validity_seconds'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'刷新令牌的有效期',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'refresh_token_validity_seconds'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'可重定向的 URI 地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'redirect_uris'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'authorized_grant_types'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'scopes'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'自动通过的授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'auto_approve_scopes'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'权限',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'authorities'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'资源',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'resource_ids'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'附加信息',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'additional_information'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'OAuth2 客户端表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_client'
GO

-- ----------------------------
-- Records of system_oauth2_client
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_oauth2_client ON
GO
SET IDENTITY_INSERT system_oauth2_client OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_oauth2_code
-- ----------------------------
DROP TABLE IF EXISTS system_oauth2_code
GO
CREATE TABLE system_oauth2_code (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    user_type smallint  NOT NULL,
    code nvarchar(64)  NOT NULL,
    client_id nvarchar(510)  NOT NULL,
    scopes nvarchar(510) DEFAULT N'' NULL,
    expires_time datetime2  NOT NULL,
    redirect_uri nvarchar(510) DEFAULT NULL NULL,
    state nvarchar(510) DEFAULT N'' NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_oauth2_code_01 ON system_oauth2_code (code)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'scopes'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'过期时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'expires_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'可重定向的 URI 地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'redirect_uri'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'state'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'OAuth2 授权码表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_code'
GO
-- ----------------------------
-- Table structure for system_oauth2_refresh_token
-- ----------------------------
DROP TABLE IF EXISTS system_oauth2_refresh_token
GO
CREATE TABLE system_oauth2_refresh_token (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    refresh_token nvarchar(64)  NOT NULL,
    user_type smallint  NOT NULL,
    client_id nvarchar(510)  NOT NULL,
    scopes nvarchar(510) DEFAULT NULL NULL,
    expires_time datetime2  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_oauth2_refresh_token_01 ON system_oauth2_refresh_token (refresh_token)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'刷新令牌',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'refresh_token'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'授权范围',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'scopes'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'过期时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'expires_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'OAuth2 刷新令牌',
    'SCHEMA', N'dbo',
    'TABLE', N'system_oauth2_refresh_token'
GO
-- ----------------------------
-- Table structure for system_operate_log
-- ----------------------------
DROP TABLE IF EXISTS system_operate_log
GO
CREATE TABLE system_operate_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    trace_id nvarchar(128) DEFAULT N'' NOT NULL,
    user_id bigint  NOT NULL,
    user_type smallint DEFAULT 0 NOT NULL,
    type nvarchar(100)  NOT NULL,
    sub_type nvarchar(100)  NOT NULL,
    biz_id bigint  NOT NULL,
    action nvarchar(4000) DEFAULT N'' NOT NULL,
    success bit DEFAULT 1 NOT NULL,
    extra nvarchar(4000) DEFAULT N'' NOT NULL,
    request_method nvarchar(32) DEFAULT N'' NULL,
    request_url nvarchar(510) DEFAULT N'' NULL,
    user_ip nvarchar(100) DEFAULT NULL NULL,
    user_agent nvarchar(1024) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_operate_log_01 ON system_operate_log (user_id)
GO
CREATE INDEX idx_system_operate_log_02 ON system_operate_log (create_time)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'日志主键',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'链路追踪编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'trace_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作模块类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'sub_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作数据模块编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'biz_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'action'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作结果',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'success'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'拓展字段',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'extra'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求方法名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'request_method'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'请求地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'request_url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'user_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'浏览器 UA',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'user_agent'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'操作日志记录 V2 版本',
    'SCHEMA', N'dbo',
    'TABLE', N'system_operate_log'
GO
-- ----------------------------
-- Table structure for system_post
-- ----------------------------
DROP TABLE IF EXISTS system_post
GO
CREATE TABLE system_post (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    code nvarchar(128)  NOT NULL,
    name nvarchar(100)  NOT NULL,
    sort int  NOT NULL,
    status smallint  NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'显示顺序',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'sort'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位信息表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_post'
GO

-- ----------------------------
-- Records of system_post
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_post ON
GO
SET IDENTITY_INSERT system_post OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_role
-- ----------------------------
DROP TABLE IF EXISTS system_role
GO
CREATE TABLE system_role (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(60)  NOT NULL,
    code nvarchar(200)  NOT NULL,
    sort int  NOT NULL,
    data_scope smallint DEFAULT 1 NOT NULL,
    data_scope_dept_ids nvarchar(1000) DEFAULT N'' NOT NULL,
    status smallint  NOT NULL,
    type smallint  NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色权限字符串',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'显示顺序',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'sort'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据范围（1：全部数据权限 2：自定数据权限 3：本部门数据权限 4：本部门及以下数据权限）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'data_scope'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'数据范围(指定部门数组)',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'data_scope_dept_ids'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色信息表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role'
GO

-- ----------------------------
-- Records of system_role
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_role ON
GO
SET IDENTITY_INSERT system_role OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_role_menu
-- ----------------------------
DROP TABLE IF EXISTS system_role_menu
GO
CREATE TABLE system_role_menu (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    role_id bigint  NOT NULL,
    menu_id bigint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_role_menu_01 ON system_role_menu (role_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'自增编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'role_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'菜单ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'menu_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色和菜单关联表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_role_menu'
GO

-- ----------------------------
-- Records of system_role_menu
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_role_menu ON
GO
SET IDENTITY_INSERT system_role_menu OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_sms_channel
-- ----------------------------
DROP TABLE IF EXISTS system_sms_channel
GO
CREATE TABLE system_sms_channel (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    signature nvarchar(24)  NOT NULL,
    code nvarchar(126)  NOT NULL,
    status smallint  NOT NULL,
    remark nvarchar(510) DEFAULT NULL NULL,
    api_key nvarchar(256)  NOT NULL,
    api_secret nvarchar(256) DEFAULT NULL NULL,
    callback_url nvarchar(510) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信签名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'signature'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'渠道编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'开启状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 的账号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'api_key'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 的秘钥',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'api_secret'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信发送回调 URL',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'callback_url'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信渠道',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_channel'
GO

-- ----------------------------
-- Records of system_sms_channel
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_sms_channel ON
GO
SET IDENTITY_INSERT system_sms_channel OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_sms_code
-- ----------------------------
DROP TABLE IF EXISTS system_sms_code
GO
CREATE TABLE system_sms_code (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    mobile nvarchar(22)  NOT NULL,
    code nvarchar(12)  NOT NULL,
    create_ip nvarchar(30)  NOT NULL,
    scene smallint  NOT NULL,
    today_index smallint  NOT NULL,
    used smallint  NOT NULL,
    used_time datetime2 DEFAULT NULL NULL,
    used_ip nvarchar(510) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_sms_code_01 ON system_sms_code (mobile)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'手机号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'mobile'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'验证码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'create_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送场景',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'scene'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'今日发送的第几条',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'today_index'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否使用',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'used'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'使用时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'used_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'使用 IP',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'used_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'手机验证码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_code'
GO
-- ----------------------------
-- Table structure for system_sms_log
-- ----------------------------
DROP TABLE IF EXISTS system_sms_log
GO
CREATE TABLE system_sms_log (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    channel_id bigint  NOT NULL,
    channel_code nvarchar(126)  NOT NULL,
    template_id bigint  NOT NULL,
    template_code nvarchar(126)  NOT NULL,
    template_type smallint  NOT NULL,
    template_content nvarchar(max)  NOT NULL,
    template_params nvarchar(max)  NOT NULL,
    api_template_id nvarchar(126)  NOT NULL,
    mobile nvarchar(22)  NOT NULL,
    user_id bigint DEFAULT NULL NULL,
    user_type smallint DEFAULT NULL NULL,
    send_status smallint DEFAULT 0 NOT NULL,
    send_time datetime2 DEFAULT NULL NULL,
    api_send_code nvarchar(126) DEFAULT NULL NULL,
    api_send_msg nvarchar(510) DEFAULT NULL NULL,
    api_request_id nvarchar(510) DEFAULT NULL NULL,
    api_serial_no nvarchar(510) DEFAULT NULL NULL,
    receive_status smallint DEFAULT 0 NOT NULL,
    receive_time datetime2 DEFAULT NULL NULL,
    api_receive_code nvarchar(126) DEFAULT NULL NULL,
    api_receive_msg nvarchar(510) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信渠道编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'channel_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信渠道编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'channel_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'template_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'template_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'template_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'template_content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信参数',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'template_params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 的模板编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_template_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'手机号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'mobile'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'send_status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'发送时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'send_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 发送结果的编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_send_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 发送失败的提示',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_send_msg'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 发送返回的唯一请求 ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_request_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 发送返回的序号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_serial_no'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'接收状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'receive_status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'接收时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'receive_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'API 接收结果的编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_receive_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'API 接收结果的说明',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'api_receive_msg'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信日志',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_log'
GO
-- ----------------------------
-- Table structure for system_sms_template
-- ----------------------------
DROP TABLE IF EXISTS system_sms_template
GO
CREATE TABLE system_sms_template (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    type smallint  NOT NULL,
    status smallint  NOT NULL,
    code nvarchar(126)  NOT NULL,
    name nvarchar(126)  NOT NULL,
    content nvarchar(510)  NOT NULL,
    params nvarchar(510)  NOT NULL,
    remark nvarchar(510) DEFAULT NULL NULL,
    api_template_id nvarchar(126)  NOT NULL,
    channel_id bigint  NOT NULL,
    channel_code nvarchar(126)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'开启状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板名称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'模板内容',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'content'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'参数数组',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'params'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信 API 的模板编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'api_template_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信渠道编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'channel_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信渠道编码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'channel_code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'短信模板',
    'SCHEMA', N'dbo',
    'TABLE', N'system_sms_template'
GO

-- ----------------------------
-- Records of system_sms_template
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_sms_template ON
GO
SET IDENTITY_INSERT system_sms_template OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_social_client
-- ----------------------------
DROP TABLE IF EXISTS system_social_client
GO
CREATE TABLE system_social_client (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(510)  NOT NULL,
    social_type smallint  NOT NULL,
    user_type smallint  NOT NULL,
    client_id nvarchar(510)  NOT NULL,
    client_secret nvarchar(510)  NOT NULL,
    agent_id nvarchar(510) DEFAULT NULL NULL,
    public_key nvarchar(max) DEFAULT NULL NULL,
    status smallint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'应用名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交平台的类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'social_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'client_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'客户端密钥',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'client_secret'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'代理编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'agent_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'publicKey 公钥',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'public_key'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交客户端表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_client'
GO

-- ----------------------------
-- Records of system_social_client
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_social_client ON
GO
SET IDENTITY_INSERT system_social_client OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_social_user
-- ----------------------------
DROP TABLE IF EXISTS system_social_user
GO
CREATE TABLE system_social_user (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    type smallint  NOT NULL,
    openid nvarchar(64)  NOT NULL,
    token nvarchar(512) DEFAULT NULL NULL,
    raw_token_info nvarchar(2048)  NOT NULL,
    nickname nvarchar(64)  NOT NULL,
    avatar nvarchar(510) DEFAULT NULL NULL,
    raw_user_info nvarchar(2048)  NOT NULL,
    code nvarchar(512)  NOT NULL,
    state nvarchar(512) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_social_user_01 ON system_social_user (type, openid)
GO
CREATE INDEX idx_system_social_user_02 ON system_social_user (type, code, state)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主键(自增策略)',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交平台的类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交 openid',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'openid'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交 token',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'token'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'原始 Token 数据，一般是 JSON 格式',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'raw_token_info'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户昵称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户头像',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'avatar'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'原始用户数据，一般是 JSON 格式',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'raw_user_info'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'最后一次的认证 code',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'code'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'最后一次的认证 state',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'state'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交用户表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user'
GO
-- ----------------------------
-- Table structure for system_social_user_bind
-- ----------------------------
DROP TABLE IF EXISTS system_social_user_bind
GO
CREATE TABLE system_social_user_bind (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    user_type smallint  NOT NULL,
    social_type smallint  NOT NULL,
    social_user_id bigint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_social_user_bind_01 ON system_social_user_bind (user_type, social_user_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'主键(自增策略)',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'user_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交平台的类型',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'social_type'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交用户的编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'social_user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'社交绑定表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_social_user_bind'
GO
-- ----------------------------
-- Table structure for system_tenant
-- ----------------------------
DROP TABLE IF EXISTS system_tenant
GO
CREATE TABLE system_tenant (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(60)  NOT NULL,
    contact_user_id bigint DEFAULT NULL NULL,
    contact_name nvarchar(60)  NOT NULL,
    contact_mobile nvarchar(1000) DEFAULT NULL NULL,
    status smallint DEFAULT 0 NOT NULL,
    websites nvarchar(2048) DEFAULT N'' NULL,
    package_id bigint  NOT NULL,
    expire_time datetime2  NOT NULL,
    account_count int  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NOT NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'联系人的用户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'contact_user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'联系人',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'contact_name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'联系手机',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'contact_mobile'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户状态',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'绑定域名数组',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'websites'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户套餐编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'package_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'过期时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'expire_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'账号数量',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'account_count'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant'
GO

-- ----------------------------
-- Records of system_tenant
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_tenant ON
GO
SET IDENTITY_INSERT system_tenant OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_tenant_package
-- ----------------------------
DROP TABLE IF EXISTS system_tenant_package
GO
CREATE TABLE system_tenant_package (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(60)  NOT NULL,
    status smallint DEFAULT 0 NOT NULL,
    remark nvarchar(512) DEFAULT N'' NULL,
    menu_ids nvarchar(max)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NOT NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'套餐编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'套餐名',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'关联的菜单编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'menu_ids'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户套餐表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_tenant_package'
GO

-- ----------------------------
-- Records of system_tenant_package
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_tenant_package ON
GO
SET IDENTITY_INSERT system_tenant_package OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_user_post
-- ----------------------------
DROP TABLE IF EXISTS system_user_post
GO
CREATE TABLE system_user_post (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint DEFAULT 0 NOT NULL,
    post_id bigint DEFAULT 0 NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'id',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'post_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户岗位表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_post'
GO

-- ----------------------------
-- Records of system_user_post
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_user_post ON
GO
SET IDENTITY_INSERT system_user_post OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_user_role
-- ----------------------------
DROP TABLE IF EXISTS system_user_role
GO
CREATE TABLE system_user_role (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    user_id bigint  NOT NULL,
    role_id bigint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_user_role_01 ON system_user_role (user_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'自增编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'user_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'角色ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'role_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户和角色关联表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_user_role'
GO

-- ----------------------------
-- Records of system_user_role
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_user_role ON
GO
SET IDENTITY_INSERT system_user_role OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for system_users
-- ----------------------------
DROP TABLE IF EXISTS system_users
GO
CREATE TABLE system_users (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    username nvarchar(60)  NOT NULL,
    password nvarchar(200) DEFAULT N'' NOT NULL,
    nickname nvarchar(60)  NOT NULL,
    remark nvarchar(1000) DEFAULT NULL NULL,
    dept_id bigint DEFAULT NULL NULL,
    post_ids nvarchar(510) DEFAULT NULL NULL,
    email nvarchar(100) DEFAULT N'' NULL,
    mobile nvarchar(22) DEFAULT N'' NULL,
    sex smallint DEFAULT 0 NULL,
    avatar nvarchar(1024) DEFAULT N'' NULL,
    status smallint DEFAULT 0 NOT NULL,
    login_ip nvarchar(100) DEFAULT N'' NULL,
    login_date datetime2 DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

CREATE INDEX idx_system_users_01 ON system_users (username)
GO
CREATE INDEX idx_system_users_02 ON system_users (mobile)
GO
CREATE INDEX idx_system_users_03 ON system_users (email)
GO
CREATE INDEX idx_system_users_04 ON system_users (dept_id)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户账号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'username'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'密码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'password'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户昵称',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'nickname'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'备注',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'remark'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'部门ID',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'dept_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'岗位编号数组',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'post_ids'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户邮箱',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'email'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'手机号码',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'mobile'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户性别',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'sex'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'头像地址',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'avatar'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'帐号状态（0正常 1停用）',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'status'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'最后登录IP',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'login_ip'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'最后登录时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'login_date'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'用户信息表',
    'SCHEMA', N'dbo',
    'TABLE', N'system_users'
GO

-- ----------------------------
-- Records of system_users
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT system_users ON
GO
SET IDENTITY_INSERT system_users OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for yudao_demo01_contact
-- ----------------------------
DROP TABLE IF EXISTS yudao_demo01_contact
GO
CREATE TABLE yudao_demo01_contact (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    sex smallint  NOT NULL,
    birthday datetime2  NOT NULL,
    description nvarchar(510)  NOT NULL,
    avatar nvarchar(1024) DEFAULT NULL NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'名字',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'性别',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'sex'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'出生年',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'birthday'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'简介',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'description'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'头像',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'avatar'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'示例联系人表',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo01_contact'
GO

-- ----------------------------
-- Records of yudao_demo01_contact
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT yudao_demo01_contact ON
GO
SET IDENTITY_INSERT yudao_demo01_contact OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for yudao_demo02_category
-- ----------------------------
DROP TABLE IF EXISTS yudao_demo02_category
GO
CREATE TABLE yudao_demo02_category (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    parent_id bigint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'名字',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'父级编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'parent_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'示例分类表',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo02_category'
GO

-- ----------------------------
-- Records of yudao_demo02_category
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT yudao_demo02_category ON
GO
SET IDENTITY_INSERT yudao_demo02_category OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for yudao_demo03_course
-- ----------------------------
DROP TABLE IF EXISTS yudao_demo03_course
GO
CREATE TABLE yudao_demo03_course (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    student_id bigint  NOT NULL,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    score smallint  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'学生编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'student_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'名字',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'分数',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'score'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'学生课程表',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_course'
GO

-- ----------------------------
-- Records of yudao_demo03_course
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT yudao_demo03_course ON
GO
SET IDENTITY_INSERT yudao_demo03_course OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for yudao_demo03_grade
-- ----------------------------
DROP TABLE IF EXISTS yudao_demo03_grade
GO
CREATE TABLE yudao_demo03_grade (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    student_id bigint  NOT NULL,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    teacher nvarchar(510)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'学生编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'student_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'名字',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'班主任',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'teacher'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'学生班级表',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_grade'
GO

-- ----------------------------
-- Records of yudao_demo03_grade
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT yudao_demo03_grade ON
GO
SET IDENTITY_INSERT yudao_demo03_grade OFF
GO
COMMIT
GO
-- @formatter:on
-- ----------------------------
-- Table structure for yudao_demo03_student
-- ----------------------------
DROP TABLE IF EXISTS yudao_demo03_student
GO
CREATE TABLE yudao_demo03_student (
    id bigint NOT NULL PRIMARY KEY IDENTITY,
    name nvarchar(200) DEFAULT N'' NOT NULL,
    sex smallint  NOT NULL,
    birthday datetime2  NOT NULL,
    description nvarchar(510)  NOT NULL,
    creator nvarchar(128) DEFAULT N'' NULL,
    create_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updater nvarchar(128) DEFAULT N'' NULL,
    update_time datetime2 DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted bit DEFAULT 0 NOT NULL,
    tenant_id bigint DEFAULT 0 NOT NULL
)
GO

EXEC sp_addextendedproperty
    'MS_Description', N'编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'名字',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'name'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'性别',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'sex'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'出生日期',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'birthday'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'简介',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'description'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'creator'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'创建时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'create_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新者',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'updater'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'更新时间',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'update_time'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'是否删除',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'deleted'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'租户编号',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student',
    'COLUMN', N'tenant_id'
GO

EXEC sp_addextendedproperty
    'MS_Description', N'学生表',
    'SCHEMA', N'dbo',
    'TABLE', N'yudao_demo03_student'
GO

-- ----------------------------
-- Records of yudao_demo03_student
-- ----------------------------
-- @formatter:off
BEGIN TRANSACTION
GO
SET IDENTITY_INSERT yudao_demo03_student ON
GO
SET IDENTITY_INSERT yudao_demo03_student OFF
GO
COMMIT
GO
-- @formatter:on
