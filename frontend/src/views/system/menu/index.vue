<template>


  <ContentWrap v-if="seedProductEnabled">
    <h2 class="text-xl font-bold">功能与权限管理</h2>
    <p class="text-gray-500">查看平台功能与角色访问规则。系统权限的实际分配请在角色管理中完成。</p>
    <el-button type="primary" plain @click="router.push('/system/role')">前往角色管理</el-button>
    <el-tabs v-model="activeTab" class="mt-16px">
      <el-tab-pane label="功能清单" name="features">
        <el-table :data="productEntries">
          <el-table-column label="功能名称" min-width="150">
            <template #default="{ row }"><Icon :icon="row.icon" class="mr-8px" />{{ row.title }}</template>
          </el-table-column>
          <el-table-column prop="description" label="用途" min-width="220" />
          <el-table-column prop="scope" label="访问范围" min-width="240" />
        </el-table>
      </el-tab-pane>
      <el-tab-pane label="角色权限矩阵" name="matrix">
        <el-alert type="info" :closable="false" title="此表根据产品前端路由规则实时计算，展示单一角色的入口访问范围，不代表后端接口授权或用户实际权限。" />
        <el-table :data="matrixRows" class="mt-12px">
          <el-table-column prop="title" label="功能" min-width="150" fixed />
          <el-table-column v-for="role in matrixRoles" :key="role.code" :label="role.label" min-width="105" align="center">
            <template #default="{ row }">
              <el-tag :type="row.allowed[role.code] ? 'success' : 'info'" effect="plain">{{ row.allowed[role.code] ? '可访问' : '不可访问' }}</el-tag>
            </template>
          </el-table-column>
        </el-table>
        <p class="text-gray-500">知识库创建与上传等操作另有权限规则；系统管理还依赖数据库菜单授权。</p>
      </el-tab-pane>
      <el-tab-pane label="技术配置" name="technical">
        <el-alert type="info" :closable="false" title="只读技术配置。业务路由与数据库系统菜单分别维护。" />
        <el-table :data="productEntries" class="mt-12px">
          <el-table-column prop="title" label="功能名称" />
          <el-table-column prop="path" label="访问路径" />
        </el-table>
        <h3 class="mt-16px">系统权限菜单</h3>
      </el-tab-pane>
    </el-tabs>
  </ContentWrap>
  <!-- 搜索工作栏 -->
  <ContentWrap v-if="!seedProductEnabled || activeTab === 'technical'">
    <el-form
      ref="queryFormRef"
      :inline="true"
      :model="queryParams"
      class="-mb-15px"
      label-width="68px"
    >
      <el-form-item label="菜单名称" prop="name">
        <el-input
          v-model="queryParams.name"
          class="!w-240px"
          clearable
          placeholder="请输入菜单名称"
          @keyup.enter="handleQuery"
        />
      </el-form-item>
      <el-form-item label="状态" prop="status">
        <el-select
          v-model="queryParams.status"
          class="!w-240px"
          clearable
          placeholder="请选择菜单状态"
        >
          <el-option
            v-for="dict in getIntDictOptions(DICT_TYPE.COMMON_STATUS)"
            :key="dict.value"
            :label="dict.label"
            :value="dict.value"
          />
        </el-select>
      </el-form-item>
      <el-form-item>
        <el-button @click="handleQuery">
          <Icon class="mr-5px" icon="ep:search" />
          搜索
        </el-button>
        <el-button @click="resetQuery">
          <Icon class="mr-5px" icon="ep:refresh" />
          重置
        </el-button>
        <el-button
          v-if="!seedProductEnabled"
          v-hasPermi="['system:menu:create']"
          plain
          type="primary"
          @click="openForm('create')"
        >
          <Icon class="mr-5px" icon="ep:plus" />
          新增
        </el-button>
        <el-button plain type="danger" @click="toggleExpandAll">
          <Icon class="mr-5px" icon="ep:sort" />
          展开/折叠
        </el-button>
        <el-button plain @click="refreshMenu">
          <Icon class="mr-5px" icon="ep:refresh" />
          刷新菜单缓存
        </el-button>
      </el-form-item>
    </el-form>
  </ContentWrap>

  <!-- 列表 -->
  <ContentWrap v-if="!seedProductEnabled || activeTab === 'technical'" v-loading="loading">
    <el-auto-resizer>
      <template #default="{ width }">
        <el-table-v2
          v-model:expanded-row-keys="expandedRowKeys"
          :columns="columns"
          :data="list"
          :expand-column-key="String(columns[0].key)"
          :height="seedProductEnabled ? 520 : 1000"
          :width="width"
          fixed
          row-key="id"
        />
      </template>
    </el-auto-resizer>
  </ContentWrap>

  <!-- 表单弹窗：添加/修改 -->
  <MenuForm ref="formRef" @success="getList" />
</template>
<script lang="tsx" setup>
import { DICT_TYPE, getIntDictOptions } from '@/utils/dict'
import { seedNavigation, seedProductEnabled, seedRouteAllowed } from '@/router/seedProduct'
import { seedSystemSections, seedLogSections, seedRoles } from '@/router/seedAccess'
import { handleTree } from '@/utils/tree'
import * as MenuApi from '@/api/system/menu'
import { MenuVO } from '@/api/system/menu'
import MenuForm from './MenuForm.vue'
import DictTag from '@/components/DictTag/src/DictTag.vue'
import { Icon } from '@/components/Icon'
import { ElButton, TableV2FixedDir, ElSwitch, type Column } from 'element-plus'
import { checkPermi } from '@/utils/permission'
import { CommonStatusEnum } from '@/utils/constants'
import { CACHE_KEY, useCache } from '@/hooks/web/useCache'
import type { VNode } from 'vue'

defineOptions({ name: 'SystemMenu' })

// 虚拟列表表格（Column<T> 的 T 为单元格数据 cellData 的类型，各列取自 MenuVO 不同字段）
const router = useRouter()
const activeTab = ref('features')
const descriptions: Record<string, string> = {
  '/index':'企业业务概览与功能导航', '/seed/assistant':'识别需求与生成业务草稿',
  '/seed/tasks':'领取与处理业务任务', '/seed/production':'品种、基地与生产计划',
  '/seed/processing':'原料及加工批次登记', '/seed/quality':'检验标准与质量管理',
  '/seed/warehouse':'仓库、入库与库存', '/seed/trace':'批次链路追溯',
  '/d0-rag':'管理资料与知识沉淀', '/ai-qa':'基于知识库的检索问答',
  '/business-assistants':'辅助研发、质检及经营业务', '/ai-capabilities':'查看模型与AI服务能力',
  '/effect-evaluation':'分析AI使用与反馈情况'
}
const matrixRoles = [
  { code: seedRoles.employee, label: '普通员工' },
  { code: seedRoles.knowledge, label: '知识管理员' },
  { code: seedRoles.lead, label: '部门负责人' },
  { code: seedRoles.product, label: 'AI产品经理' },
  { code: seedRoles.technical, label: '技术管理员' },
  { code: 'super_admin', label: '超级管理员' },
  { code: 'seed_rd_operator', label: '研发人员' },
  { code: 'seed_production_operator', label: '生产人员' },
  { code: 'seed_production_reviewer', label: '生产审核员' },
  { code: 'seed_processing_operator', label: '加工人员' },
  { code: 'seed_quality_operator', label: '质检人员' },
  { code: 'seed_quality_reviewer', label: '质量审核员' },
  { code: 'seed_warehouse_operator', label: '仓储人员' },
  { code: 'seed_warehouse_manager', label: '仓库管理员' },
  { code: 'seed_business_dispatcher', label: '业务调度员' }
]
const matrixRows = [...seedNavigation.map(entry => ({ title: entry.title, path: entry.path })), { title: '菜单管理', path: '/system/menu' }].map(entry => ({
  title: entry.title,
  allowed: Object.fromEntries(matrixRoles.map(role => [role.code, seedRouteAllowed(entry.path, [role.code])]))
}))
const productEntries = seedNavigation.map(entry => ({
  title: entry.title, path: entry.path, icon: entry.icon, description: descriptions[entry.path],
  scope: !('access' in entry) ? '已登录用户' :
    matrixRoles.filter(role => seedRouteAllowed(entry.path, [role.code])).map(role => role.label).join('、') || '无匹配角色'
}))
const columns: Column<MenuVO[keyof MenuVO]>[] = [
  {
    key: 'name',
    title: '菜单名称',
    dataKey: 'name',
    width: 250,
    fixed: TableV2FixedDir.LEFT
  },
  {
    key: 'icon',
    title: '图标',
    dataKey: 'icon',
    width: 100,
    align: 'center',
    cellRenderer: ({ cellData: icon }) => (
      <Icon icon={typeof icon === 'string' ? icon : undefined} />
    )
  },
  {
    key: 'sort',
    title: '排序',
    dataKey: 'sort',
    width: 60
  },
  {
    key: 'permission',
    title: '权限标识',
    dataKey: 'permission',
    width: 300
  },
  {
    key: 'component',
    title: '组件路径',
    dataKey: 'component',
    width: 500
  },
  {
    key: 'componentName',
    title: '组件名称',
    dataKey: 'componentName',
    width: 200
  },
  {
    key: 'status',
    title: '状态',
    dataKey: 'status',
    width: 60,
    fixed: TableV2FixedDir.RIGHT,
    cellRenderer: ({ rowData }) => {
      // 检查权限
      if (seedProductEnabled || !checkPermi(['system:menu:update'])) {
        return <DictTag type={DICT_TYPE.COMMON_STATUS} value={rowData.status} />
      }

      // 如果有权限，渲染 ElSwitch
      return (
        <ElSwitch
          v-model={rowData.status}
          active-value={CommonStatusEnum.ENABLE}
          inactive-value={CommonStatusEnum.DISABLE}
          loading={menuStatusUpdating.value[rowData.id]}
          class="ml-4px"
          onChange={(val) => {
            // active/inactive-value 均为数字状态（0 开启、1 禁用），收窄 change 的联合类型
            if (typeof val === 'number') handleStatusChanged(rowData, val)
          }}
        />
      )
    }
  },
  {
    key: 'operations',
    title: '操作',
    align: 'center',
    width: 160,
    fixed: TableV2FixedDir.RIGHT,
    cellRenderer: ({ rowData }) => {
      // 定义按钮列表
      const buttons: VNode[] = []
      if (seedProductEnabled) return <span>权限配置保留</span>

      // 检查权限并添加按钮
      if (checkPermi(['system:menu:update'])) {
        buttons.push(
          <ElButton key="edit" link type="primary" onClick={() => openForm('update', rowData.id)}>
            修改
          </ElButton>
        )
      }
      if (checkPermi(['system:menu:create'])) {
        buttons.push(
          <ElButton
            key="create"
            link
            type="primary"
            onClick={() => openForm('create', undefined, rowData.id)}
          >
            新增
          </ElButton>
        )
      }
      if (checkPermi(['system:menu:delete'])) {
        buttons.push(
          <ElButton key="delete" link type="danger" onClick={() => handleDelete(rowData.id)}>
            删除
          </ElButton>
        )
      }
      // 如果没有权限，返回空内容（cellRenderer 需返回 VNode）
      if (buttons.length === 0) {
        return <></>
      }
      // 渲染按钮列表
      return <>{buttons}</>
    }
  }
]

const { wsCache } = useCache()
const { t } = useI18n() // 国际化
const message = useMessage() // 消息弹窗

const loading = ref(true) // 列表的加载中
const list = ref<any[]>([]) // 列表的数据
const queryParams = reactive({
  name: undefined,
  status: undefined
})
const queryFormRef = ref() // 搜索的表单
const isExpandAll = ref(false) // 是否展开，默认全部折叠

// 添加展开行控制
const expandedRowKeys = ref<number[]>([])

/** 查询列表 */
const getList = async () => {
  loading.value = true
  try {
    if (!seedProductEnabled) {
      list.value = handleTree(await MenuApi.getMenuList(queryParams))
      return
    }
    const data: MenuVO[] = await MenuApi.getMenuList({})
    const root = data.find(item => item.parentId === 0 && item.path === '/system')
    if (!root) { list.value = []; return }
    const allowed = new Set<number>([root.id])
    const children = data.filter(item => item.parentId === root.id && seedSystemSections.includes(item.path))
    const include = (item: MenuVO) => {
      if (allowed.has(item.id)) return
      allowed.add(item.id)
      data.filter(child => child.parentId === item.id).forEach(include)
    }
    children.forEach(item => {
      if (item.path === 'log') {
        allowed.add(item.id)
        data.filter(child => child.parentId === item.id && seedLogSections.includes(child.path)).forEach(include)
      } else include(item)
    })
    const selected = data.filter(item => allowed.has(item.id))
    const matched = new Set<number>()
    const name = String(queryParams.name ?? '').trim().toLowerCase()
    selected.filter(item => (!name || item.name.toLowerCase().includes(name)) &&
      (queryParams.status == null || item.status === queryParams.status)).forEach(item => {
      let current: MenuVO | undefined = item
      while (current && !matched.has(current.id)) {
        matched.add(current.id)
        const parentId: number = current.parentId
        current = selected.find(parent => parent.id === parentId)
      }
    })
    list.value = handleTree(selected.filter(item => matched.has(item.id)))
  } finally {
    loading.value = false
  }
}

/** 搜索按钮操作 */
const handleQuery = () => {
  getList()
}

/** 重置按钮操作 */
const resetQuery = () => {
  queryFormRef.value.resetFields()
  handleQuery()
}

/** 添加/修改操作 */
const formRef = ref()
const openForm = (type: string, id?: number, parentId?: number) => {
  formRef.value.open(type, id, parentId)
}

/** 展开/折叠操作 */
const toggleExpandAll = () => {
  if (!isExpandAll.value) {
    // 展开所有
    expandedRowKeys.value = list.value.map((item) => item.id)
  } else {
    // 折叠所有
    expandedRowKeys.value = []
  }
  isExpandAll.value = !isExpandAll.value
}

/** 刷新菜单缓存按钮操作 */
const refreshMenu = async () => {
  try {
    await message.confirm('即将更新缓存刷新浏览器！', '刷新菜单缓存')
    // 清空，从而触发刷新
    wsCache.delete(CACHE_KEY.USER)
    wsCache.delete(CACHE_KEY.ROLE_ROUTERS)
    // 刷新浏览器
    location.reload()
  } catch {}
}

/** 删除按钮操作 */
const handleDelete = async (id: number) => {
  try {
    // 删除的二次确认
    await message.delConfirm()
    // 发起删除
    await MenuApi.deleteMenu(id)
    message.success(t('common.delSuccess'))
    // 刷新列表
    await getList()
  } catch {}
}

/** 开启/关闭菜单的状态 */
const menuStatusUpdating = ref({}) // 菜单状态更新中的 menu 映射。key：菜单编号，value：是否更新中
const handleStatusChanged = async (menu: MenuVO, val: number) => {
  // 1. 标记 menu.id 更新中
  menuStatusUpdating.value[menu.id] = true
  try {
    // 2. 发起更新状态
    menu.status = val
    await MenuApi.updateMenu(menu)
  } finally {
    // 3. 标记 menu.id 更新完成
    menuStatusUpdating.value[menu.id] = false
  }
}

/** 初始化 **/
onMounted(() => {
  getList()
})
</script>
