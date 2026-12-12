<template>
  <ContentWrap v-if="isSuperAdmin">
    <el-alert title="演示组织架构：可补齐研发、生产、加工、质量、仓储部门及对应岗位，不覆盖已有数据。" type="info" :closable="false" />
    <el-button class="mt-12px" type="primary" :loading="orgInitializing" @click="initializeOrganization">补齐演示部门和岗位</el-button>
  </ContentWrap>
  <!-- 搜索工作栏 -->
  <ContentWrap>
    <el-form
      class="-mb-15px"
      :model="queryParams"
      ref="queryFormRef"
      :inline="true"
      label-width="68px"
    >
      <el-form-item label="部门名称" prop="name">
        <el-input
          v-model="queryParams.name"
          placeholder="请输入部门名称"
          clearable
          @keyup.enter="handleQuery"
          class="!w-240px"
        />
      </el-form-item>
      <el-form-item label="部门状态" prop="status">
        <el-select
          v-model="queryParams.status"
          placeholder="请选择部门状态"
          clearable
          class="!w-240px"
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
        <el-button @click="handleQuery"><Icon icon="ep:search" class="mr-5px" /> 搜索</el-button>
        <el-button @click="resetQuery"><Icon icon="ep:refresh" class="mr-5px" /> 重置</el-button>
        <el-button
          type="primary"
          plain
          @click="openForm('create')"
          v-hasPermi="['system:dept:create']"
        >
          <Icon icon="ep:plus" class="mr-5px" /> 新增
        </el-button>
        <el-button type="danger" plain @click="toggleExpandAll">
          <Icon icon="ep:sort" class="mr-5px" /> 展开/折叠
        </el-button>
        <el-button
          type="danger"
          plain
          :disabled="checkedIds.length === 0"
          @click="handleDeleteBatch"
          v-hasPermi="['system:dept:delete']"
        >
          <Icon icon="ep:delete" class="mr-5px" /> 批量删除
        </el-button>
      </el-form-item>
    </el-form>
  </ContentWrap>

  <!-- 列表 -->
  <ContentWrap>
    <el-table
      v-loading="loading"
      :data="list"
      row-key="id"
      :default-expand-all="isExpandAll"
      v-if="refreshTable"
      @selection-change="handleRowCheckboxChange"
    >
      <el-table-column type="selection" width="55" />
      <el-table-column prop="name" label="部门名称" />
      <el-table-column prop="leader" label="负责人">
        <template #default="scope">
          {{ userList.find((user) => user.id === scope.row.leaderUserId)?.nickname }}
        </template>
      </el-table-column>
      <el-table-column prop="sort" label="排序" />
      <el-table-column prop="status" label="状态">
        <template #default="scope">
          <dict-tag :type="DICT_TYPE.COMMON_STATUS" :value="scope.row.status" />
        </template>
      </el-table-column>
      <el-table-column
        label="创建时间"
        align="center"
        prop="createTime"
        width="180"
        :formatter="dateFormatter"
      />
      <el-table-column label="操作" align="center" min-width="200">
        <template #default="scope">
          <el-button v-if="isSuperAdmin && scope.row.status === 0" link type="primary" @click="openPostConfig(scope.row)">配置岗位</el-button>
          <el-button
            link
            type="primary"
            @click="openForm('update', scope.row.id)"
            v-hasPermi="['system:dept:update']"
          >
            修改
          </el-button>
          <el-button
            link
            type="danger"
            @click="handleDelete(scope.row.id)"
            v-hasPermi="['system:dept:delete']"
          >
            删除
          </el-button>
        </template>
      </el-table-column>
    </el-table>
  </ContentWrap>

  <!-- 表单弹窗：添加/修改 -->
  <DeptForm ref="formRef" @success="getList" />
  <el-dialog v-model="postConfigVisible" title="配置部门岗位" width="520px" :close-on-click-modal="false" :close-on-press-escape="!postConfigBusy" :show-close="!postConfigBusy">
    <div v-loading="postConfigBusy">
      <p>所属部门：{{ postConfigDept?.name }}</p>
      <el-select v-model="selectedPostIds" multiple filterable style="width: 100%" placeholder="请选择关联岗位" :disabled="!postConfigReady || postConfigBusy">
        <el-option v-for="post in postOptions" :key="post.id" :label="post.name" :value="post.id" />
      </el-select>
      <p>岗位关联不会自动改变员工角色权限。清空后保存将移除该部门全部岗位关联。</p>
    </div>
    <template #footer>
      <el-button :disabled="postConfigBusy" @click="postConfigVisible = false">取消</el-button>
      <el-button type="primary" :loading="postConfigBusy" :disabled="!postConfigReady" @click="savePostConfig">保存配置</el-button>
    </template>
  </el-dialog>
</template>
<script lang="ts" setup>
import { DICT_TYPE, getIntDictOptions } from '@/utils/dict'
import { dateFormatter } from '@/utils/formatTime'
import { handleTree } from '@/utils/tree'
import * as DeptApi from '@/api/system/dept'
import DeptForm from './DeptForm.vue'
import * as PostApi from '@/api/system/post'
import { useUserStore } from '@/store/modules/user'
import { ElMessageBox } from 'element-plus'
import * as UserApi from '@/api/system/user'

defineOptions({ name: 'SystemDept' })

const message = useMessage() // 消息弹窗
const { t } = useI18n() // 国际化

const loading = ref(true) // 列表的加载中
const list = ref() // 列表的数据
const queryParams = reactive({
  pageNo: 1,
  pageSize: 100,
  name: undefined,
  status: undefined
})
const queryFormRef = ref() // 搜索的表单
const isExpandAll = ref(true) // 是否展开，默认全部展开
const refreshTable = ref(true) // 重新渲染表格状态
const userList = ref<UserApi.UserVO[]>([]) // 用户列表

/** 查询部门列表 */
const getList = async () => {
  loading.value = true
  try {
    const data = await DeptApi.getDeptList(queryParams)
    list.value = handleTree(data)
  } finally {
    loading.value = false
  }
}

const isSuperAdmin = computed(() => useUserStore().getRoles.includes('super_admin'))
const postConfigVisible = ref(false)
const postConfigBusy = ref(false)
const postConfigReady = ref(false)
const postConfigDept = ref<DeptApi.DeptVO>()
type DeptPostOption = PostApi.PostVO & { id: number }
const postOptions = ref<DeptPostOption[]>([])
const selectedPostIds = ref<number[]>([])
const openPostConfig = async (dept: DeptApi.DeptVO) => {
  if (!isSuperAdmin.value || postConfigBusy.value) return
  postConfigDept.value = dept
  postConfigReady.value = false
  postOptions.value = []
  selectedPostIds.value = []
  postConfigVisible.value = true
  postConfigBusy.value = true
  try {
    const [posts, ids] = await Promise.all([PostApi.getSimplePostList(), DeptApi.getDeptPostIds(dept.id)])
    postOptions.value = posts.filter((post): post is DeptPostOption => typeof post.id === 'number')
    selectedPostIds.value = ids
    postConfigReady.value = true
  } catch {
    message.error('岗位配置加载失败，请关闭后重试')
  } finally {
    postConfigBusy.value = false
  }
}
const savePostConfig = async () => {
  if (!isSuperAdmin.value || !postConfigReady.value || postConfigBusy.value || !postConfigDept.value) return
  postConfigBusy.value = true
  try {
    await DeptApi.replaceDeptPosts(postConfigDept.value.id, selectedPostIds.value)
    message.success('岗位配置已保存')
    postConfigVisible.value = false
  } catch {
    message.error('保存失败，请检查岗位状态后重试')
  } finally {
    postConfigBusy.value = false
  }
}
const orgInitializing = ref(false)
const initializeOrganization = async () => {
  if (!isSuperAdmin.value || orgInitializing.value) return
  try {
    await ElMessageBox.confirm('仅补齐缺少的演示部门和岗位，不修改已有人员或权限。继续吗？', '组织架构初始化')
  } catch {
    return
  }
  orgInitializing.value = true
  let created = 0
  try {
    const departments: DeptApi.DeptVO[] = await DeptApi.getDeptList({})
    const roots = departments.filter(d => d.parentId === 0 && d.status === 0)
    if (roots.length !== 1) {
      message.error('需要唯一启用的总部部门，请先维护组织架构')
      return
    }
    const root = roots[0]
    const posts: PostApi.PostVO[] = []
    for (let pageNo = 1; ; pageNo++) {
      const page = await PostApi.getPostPage({ pageNo, pageSize: 100 })
      posts.push(...page.list)
      if (posts.length >= page.total) break
      if (!page.list.length) throw new Error('岗位分页数据不完整')
    }
    const inactive: string[] = []
    const templates = [
      ['研发部', 'RD', '研发'], ['生产部', 'PROD', '生产'],
      ['加工部', 'PROC', '加工'], ['质量部', 'QA', '质检'], ['仓储部', 'WH', '仓储']
    ]
    for (const [index, [name, code, prefix]] of templates.entries()) {
      const existingDept = departments.find(d => d.parentId === root.id && d.name === name)
      if (existingDept && existingDept.status !== 0) inactive.push(name)
      let deptId = existingDept?.id
      const templatePostIds: number[] = []
      if (!existingDept) {
        deptId = await DeptApi.createDept({ name, parentId: root.id, sort: (index + 1) * 10, status: 0 } as DeptApi.DeptVO)
        created++
      }
      for (const [suffix, label] of [['STAFF', '专员'], ['LEAD', '主管']]) {
        const postCode = 'SEED_' + code + '_' + suffix
        const postName = prefix + label
        const existingPost = posts.find(p => p.code === postCode || p.name === postName)
        if (existingPost && existingPost.status !== 0) inactive.push(postName)
        if (!existingPost) {
          const postId = await PostApi.createPost({ code: postCode, name: postName, sort: (index + 1) * 10, status: 0, remark: '演示岗位' })
          if (typeof postId === 'number') templatePostIds.push(postId)
          created++
        } else if (existingPost.status === 0 && existingPost.code === postCode && existingPost.id !== undefined) {
          templatePostIds.push(existingPost.id)
        }
      }
      if (typeof deptId === 'number' && (!existingDept || existingDept.status === 0) && templatePostIds.length) {
        const current = await DeptApi.getDeptPostIds(deptId)
        if (current.length === 0) await DeptApi.replaceDeptPosts(deptId, templatePostIds)
      }
    }
    if (inactive.length) {
      message.warning('新增 ' + created + ' 项；以下已有记录停用，请人工确认：' + inactive.join('、'))
    } else {
      message.success('初始化完成，新增 ' + created + ' 项')
    }
  } catch {
    message.error('初始化未全部完成，已新增 ' + created + ' 项。请检查已有数据及停用岗位后重试')
  } finally {
    orgInitializing.value = false
    await getList()
  }
}

/** 展开/折叠操作 */
const toggleExpandAll = () => {
  refreshTable.value = false
  isExpandAll.value = !isExpandAll.value
  nextTick(() => {
    refreshTable.value = true
  })
}

/** 搜索按钮操作 */
const handleQuery = () => {
  getList()
}

/** 重置按钮操作 */
const resetQuery = () => {
  queryParams.pageNo = 1
  queryFormRef.value.resetFields()
  handleQuery()
}

/** 添加/修改操作 */
const formRef = ref()
const openForm = (type: string, id?: number) => {
  formRef.value.open(type, id)
}

/** 删除按钮操作 */
const handleDelete = async (id: number) => {
  try {
    // 删除的二次确认
    await message.delConfirm()
    // 发起删除
    await DeptApi.deleteDept(id)
    message.success(t('common.delSuccess'))
    // 刷新列表
    await getList()
  } catch {}
}

/** 批量删除按钮操作 */
const checkedIds = ref<number[]>([])
const handleRowCheckboxChange = (rows: DeptApi.DeptVO[]) => {
  checkedIds.value = rows.map((row) => row.id)
}

const handleDeleteBatch = async () => {
  try {
    // 删除的二次确认
    await message.delConfirm()
    // 发起批量删除
    await DeptApi.deleteDeptList(checkedIds.value)
    checkedIds.value = []
    message.success(t('common.delSuccess'))
    // 刷新列表
    await getList()
  } catch {}
}

/** 初始化 **/
onMounted(async () => {
  await getList()
  // 获取用户列表
  userList.value = await UserApi.getSimpleUserList()
})
</script>
