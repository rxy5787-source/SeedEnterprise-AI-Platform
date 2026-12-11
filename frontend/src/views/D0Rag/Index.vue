<template>
  <SeedPage v-if="!askOnly && seedProductEnabled" title="知识资产中心" description="管理业务知识库与文档，为AI问答提供可追溯的资料" :loading="busy" :error="error">
    <template #actions><el-button v-if="sessionExpired" @click="relogin">重新登录</el-button><el-button v-if="canManage && !assetDetail" type="primary" @click="createVisible = true">＋ 新建知识库</el-button></template>
    <template v-if="!assetDetail">
      <SeedMetric label="可访问知识库" :value="libraries.length" detail="当前账号可访问的知识资产" />
      <SeedPanel title="我的知识库">
        <div class="asset-toolbar"><el-input v-model="libraryKeyword" clearable placeholder="搜索知识库名称或说明" /><el-select v-model="libraryCategory" clearable placeholder="全部分类"><el-option v-for="item in categories" :key="item" :label="item" :value="item" /></el-select></div>
        <div class="library-grid"><el-card v-for="library in visibleLibraries" :key="library.id" shadow="hover"><div class="library-title"><Icon icon="ep:folder-opened" /><strong>{{ library.name }}</strong></div><el-tag effect="plain">{{ library.category || '未分类' }}</el-tag><p class="library-description">{{ library.description || '暂无说明' }}</p><div class="library-footer"><span>{{ library.document_count ?? '—' }} 份文档</span><el-button type="primary" link @click="enterLibrary(library.id)">进入知识库 <Icon icon="ep:arrow-right" /></el-button></div></el-card></div>
        <el-empty v-if="!visibleLibraries.length && !busy" :description="libraries.length ? '没有匹配的知识库' : '暂无可访问知识库'" />
      </SeedPanel>
      <SeedPanel title="共享知识库" description="已授权的部门及企业知识；支持只读文档列表与独立问答">
        <el-button :disabled="busy" @click="loadShared">刷新共享列表</el-button>
        <el-alert v-if="sharedError" :title="sharedError" type="warning" :closable="false"/>
        <el-table :data="sharedLibraries" empty-text="暂无授权共享知识库">
          <el-table-column prop="name" label="知识库"/>
          <el-table-column prop="category" label="分类"/>
          <el-table-column label="共享范围"><template #default="{row}">{{scopeNames[row.scope]}}</template></el-table-column>
          <el-table-column prop="document_count" label="文档数"/><el-table-column label="操作"><template #default="{row}"><el-button link type="primary" @click="openShared(row)">查看及提问</el-button></template></el-table-column>
        </el-table>
      </SeedPanel>
    </template>
    <template v-else>
      <SeedPanel :title="currentLibrary?.name" :description="currentLibrary?.description || '暂无说明'"><template #actions><el-button @click="assetDetail = false">返回知识库列表</el-button><el-button type="primary" @click="goToAsk">前往智能问答</el-button></template><el-tag>{{ currentLibrary?.category || '未分类' }}</el-tag><el-tag type="info" class="ml-8px">{{ scopeNames[currentLibrary?.scope || "PRIVATE"] }}</el-tag><el-button v-if="canManage" :disabled="busy" @click="openSharing">共享设置</el-button></SeedPanel>
      <div class="library-grid"><SeedMetric label="当前库文档" :value="documents.length" /><SeedMetric label="索引片段" :value="documents.reduce((sum, doc) => sum + (doc.chunks || 0), 0)" /></div>
      <SeedPanel title="文档管理" description="上传资料后自动解析并建立索引"><template #actions><el-button :disabled="busy" @click="loadDocuments">刷新</el-button><el-button v-if="canManage" type="primary" @click="uploadVisible = true">＋ 上传文档</el-button></template><el-alert v-if="importStatus" :title="importStatus" type="success" :closable="false" /><el-input v-model="keyword" clearable placeholder="按文件名搜索" class="asset-search" />
          <el-table :data="filteredDocuments" empty-text="暂无匹配文档" stripe>
            <el-table-column prop="name" label="文档名称" min-width="180" />
            <el-table-column label="文本大小" width="110"><template #default="{ row }">{{ row.size_bytes == null ? '—' : (row.size_bytes / 1024).toFixed(1) + ' KiB' }}</template></el-table-column>
            <el-table-column prop="chunks" label="索引片段" width="100" />
            <el-table-column label="索引状态" width="110"><template #default="{ row }"><el-tag :type="row.chunks > 0 ? 'success' : 'info'">{{ row.chunks > 0 ? '已索引' : '未确认' }}</el-tag></template></el-table-column>
            <el-table-column label="入库时间 (UTC)" min-width="170"><template #default="{ row }">{{ row.created_at || '历史记录' }}</template></el-table-column>
          </el-table>

      </SeedPanel>
    </template>
    <el-dialog v-model="sharedVisible" :title="sharedCurrent?.name || '共享知识库'" width="min(800px,94vw)" @closed="clearShared">
      <el-alert title="只读访问；问答历史仅本人可见，共享范围变更后清除。" type="info" :closable="false"/>
      <el-alert v-if="sharedReadError" :title="sharedReadError" type="warning" :closable="false"/>
      <el-table :data="sharedDocuments" v-loading="sharedBusy"><el-table-column prop="name" label="文档名称"/><el-table-column prop="chunks" label="索引片段"/></el-table>
      <el-collapse><el-collapse-item title="我的共享问答历史"><el-button :disabled="sharedBusy" @click="refreshSharedHistory">刷新历史</el-button><el-empty v-if="!sharedHistory.length" description="暂无可访问历史"/><article v-for="turn in sharedHistory" :key="turn.id"><strong>{{turn.question}}</strong><p class="excerpt">{{turn.answer}}</p><details v-for="source in turn.sources" :key="source.reference"><summary>{{source.name}} · 第{{source.number}}段</summary><p class="excerpt">{{source.excerpt}}</p></details></article></el-collapse-item></el-collapse>
      <el-input v-model.trim="sharedQuestion" type="textarea" maxlength="500" show-word-limit placeholder="输入业务问题" :disabled="sharedBusy"/>
      <el-button type="primary" :loading="sharedBusy" :disabled="!sharedQuestion || !sharedCurrent" @click="askShared">检索并回答</el-button>
      <section v-if="sharedAnswer"><p class="excerpt">{{sharedAnswer.answer}}</p><details v-for="source in sharedAnswer.sources" :key="source.reference"><summary>[{{source.reference}}] {{source.name}} · 第{{source.number}}段</summary><p class="excerpt">{{source.excerpt}}</p></details></section>
    </el-dialog>
    <el-dialog v-model="sharingVisible" title="知识库共享设置" width="min(480px,94vw)">
      <el-alert title="共享将允许授权员工检索库内全部文档，请先确认资料可公开范围。" type="warning" :closable="false"/>
      <el-radio-group v-model="sharingScope">
        <el-radio value="PRIVATE">仅本人</el-radio><el-radio value="DEPARTMENT">本部门</el-radio><el-radio value="TENANT" :disabled="!canPublish">企业公共</el-radio>
      </el-radio-group>
      <el-collapse><el-collapse-item title="共享变更记录">
        <el-button :loading="auditBusy" @click="loadSharingAudit">刷新记录</el-button>
        <el-alert v-if="auditError" :title="auditError" type="warning" :closable="false"/>
        <el-table :data="sharingAudit" empty-text="暂无记录">
          <el-table-column prop="created_at" label="变更时间（UTC）"/>
          <el-table-column label="原范围"><template #default="{row}">{{scopeNames[row.old_scope]}} {{row.old_dept||''}}</template></el-table-column>
          <el-table-column label="新范围"><template #default="{row}">{{scopeNames[row.new_scope]}} {{row.new_dept||''}}</template></el-table-column>
        </el-table>
      </el-collapse-item></el-collapse>
      <template #footer><el-button @click="sharingVisible=false">取消</el-button><el-button type="primary" :loading="busy" @click="saveSharing">确认修改</el-button></template>
    </el-dialog>
    <el-dialog v-model="createVisible" title="新建知识库" width="min(520px, 94vw)" :close-on-click-modal="!busy" :show-close="!busy" :close-on-press-escape="!busy"><el-form label-position="top"><el-form-item label="知识库名称" required><el-input v-model.trim="name" maxlength="100" show-word-limit /></el-form-item><el-form-item label="业务分类"><el-select v-model="category"><el-option v-for="item in categories" :key="item" :label="item" :value="item" /></el-select></el-form-item><el-form-item label="知识库说明"><el-input v-model.trim="description" type="textarea" maxlength="300" show-word-limit /></el-form-item></el-form><el-alert v-if="error" :title="error" type="error" :closable="false" /><template #footer><el-button :disabled="busy" @click="createVisible = false">取消</el-button><el-button type="primary" :loading="busy" :disabled="!name || busy" @click="create">创建知识库</el-button></template></el-dialog>
    <el-dialog v-model="uploadVisible" title="上传文档" width="min(520px, 94vw)" :close-on-click-modal="!busy" :show-close="!busy" :close-on-press-escape="!busy"><p>支持 UTF-8 TXT 或 Markdown，单文件最多 64 KiB。</p><input ref="assetFileInput" type="file" accept=".txt,.md" :disabled="busy" /><el-alert v-if="error" :title="error" type="error" :closable="false" /><p v-if="activity" role="status">{{ activity }}</p><template #footer><el-button :disabled="busy" @click="uploadVisible = false">取消</el-button><el-button type="primary" :loading="busy" @click="upload">上传并索引</el-button></template></el-dialog>
  </SeedPage>
  <ContentWrap v-else>
    <section class="rag-page" :class="{ 'chat-page': askOnly }">
      <h1>{{ askOnly ? 'AI智能问答' : '知识资产中心' }}</h1>
      <template v-if="!askOnly">
        <p class="muted">统一管理种业资料，为智能问答提供可追溯的知识来源。</p>
        <div class="asset-stats">
          <el-card shadow="never">可访问知识库 <h2>{{ libraries.length }}</h2></el-card>
          <el-card shadow="never">当前库文档 <h2>{{ documents.length }}</h2></el-card>
          <el-card shadow="never">当前库索引片段 <h2>{{ documents.reduce((sum, doc) => sum + (doc.chunks || 0), 0) }}</h2></el-card>
        </div>
      </template>
      <el-alert v-if="error" :title="error" type="error" role="alert" show-icon :closable="false" />
      <el-button v-if="sessionExpired" link type="primary" @click="relogin">重新登录</el-button>

      <form v-if="!askOnly && canManage" @submit.prevent="create">
        <label>知识库名称
          <el-input v-model.trim="name" aria-label="知识库名称" required maxlength="100" />
        </label>
        <label>业务分类
          <el-select v-model="category"><el-option v-for="item in categories" :key="item" :label="item" :value="item" /></el-select>
        </label>
        <label>知识库说明
          <el-input v-model.trim="description" maxlength="300" placeholder="资料范围及使用目的" />
        </label>
        <el-button native-type="submit" type="primary" :disabled="busy || !name">创建知识库</el-button>
      </form>
      <label>当前知识库
        <el-select v-model="selected" aria-label="当前知识库" placeholder="请选择知识库"
          :disabled="busy" @change="loadDocuments">
          <el-option v-for="library in libraries" :key="library.id" :label="library.name" :value="library.id" />
        </el-select>
      </label>

      <p v-if="!busy && libraries.length === 0 && !error">{{ canManage ? '暂无知识库，请先创建。' : '当前账号暂无可用知识库。' }}</p>
      <div v-if="selected !== undefined || askOnly">
        <p v-if="!askOnly" class="muted">{{ currentLibrary?.category || '未分类' }} · {{ currentLibrary?.description || '暂无说明' }} · {{ scopeNames[currentLibrary?.scope || 'PRIVATE'] }}</p>
        <form v-if="!askOnly && canManage" @submit.prevent="upload">
          <label>上传 UTF-8 TXT 或 Markdown（最多 64 KiB）
            <input ref="fileInput" type="file" accept=".txt,.md" :disabled="busy" required />
          </label>
          <el-button native-type="submit" type="primary" :disabled="busy">上传并索引</el-button>
        </form>
        <p v-if="importStatus" role="status">{{ importStatus }}</p>
        <template v-if="!askOnly">
          <h2>文档资产</h2>
          <el-input v-model.trim="keyword" clearable placeholder="按文件名搜索" class="asset-search" />
          <el-table :data="filteredDocuments" empty-text="暂无匹配文档" stripe>
            <el-table-column prop="name" label="文档名称" min-width="180" />
            <el-table-column label="文本大小" width="110"><template #default="{ row }">{{ row.size_bytes == null ? '—' : (row.size_bytes / 1024).toFixed(1) + ' KiB' }}</template></el-table-column>
            <el-table-column prop="chunks" label="索引片段" width="100" />
            <el-table-column label="索引状态" width="110"><template #default="{ row }"><el-tag :type="row.chunks > 0 ? 'success' : 'info'">{{ row.chunks > 0 ? '已索引' : '未确认' }}</el-tag></template></el-table-column>
            <el-table-column label="入库时间 (UTC)" min-width="170"><template #default="{ row }">{{ row.created_at || '历史记录' }}</template></el-table-column>
          </el-table>
        </template>
        <RouterLink v-if="seedProductEnabled && !askOnly" :to="{ path: '/ai-qa', query: { library: selected } }">前往 AI智能问答</RouterLink>
        <div v-else-if="askOnly" class="chat-layout">
          <aside class="chat-history">
            <el-button type="primary" :disabled="busy || selected === undefined" @click="newSession">＋ 新建会话</el-button>
            <h3>历史会话</h3>
            <el-input v-model="sessionKeyword" clearable placeholder="搜索当前知识库会话" aria-label="搜索会话" />
            <p v-if="!sessions.length" class="muted">暂无历史会话</p>
            <el-button v-for="session in filteredSessions" :key="session.id" :type="session.id === activeSession ? 'primary' : 'default'" :disabled="busy" @click="openSession(session.id)"><span class="session-title" :title="session.title">{{ session.title }}</span></el-button>
            <el-empty v-if="sessions.length && !filteredSessions.length" :image-size="48" description="没有匹配的会话" />
          </aside>
          <main class="chat-main">
            <header class="chat-heading"><div><strong>{{ sessions.find(s => s.id === activeSession)?.title || '新会话' }}</strong><p class="muted">{{ currentLibrary?.name }} · 知识库问答</p></div><el-tag effect="plain" type="info">原文溯源</el-tag></header>
            <div class="chat-scroll" ref="chatScroll">
            <div v-if="!turns.length && !pendingQuestion" class="chat-welcome"><h2>有什么业务问题需要查询？</h2><el-alert v-if="selected === undefined" title="请先选择已授权的知识库。没有可用知识库时，可前往知识资产中心查看共享资料或联系管理员授权。" type="info" :closable="false" /><p class="muted">基于当前知识库回答，并提供原文依据。每次提问独立检索，请写明对象。</p><div class="suggestions"><el-button v-for="prompt in prompts" :key="prompt" :disabled="busy" @click="question = prompt">{{ prompt }}</el-button></div></div>
            <article v-for="turn in turns" :key="turn.id" class="chat-turn">
              <div class="chat-user"><p class="chat-question">{{ turn.question }}</p></div>
              <div class="answer-label"><Icon icon="ep:chat-dot-round" /> AI 助手</div>
              <p class="excerpt">{{ turn.answer }}</p>
              <p v-if="turn.sources.length" class="source-label">参考资料（{{ turn.sources.length }}）</p>
              <details v-for="source in turn.sources" :key="source.reference">
                <summary>[{{ source.reference }}] {{ source.name }} · 第 {{ source.number }} 段</summary>
                <p class="excerpt">{{ source.excerpt }}</p>
              </details>
              <p class="muted">{{ (turn.elapsed_ms / 1000).toFixed(2) }} 秒 · {{ turn.sources.length }} 条引用</p>
              <el-button size="small" :type="turn.feedback === 'helpful' ? 'success' : 'default'" :disabled="busy" @click="rate(turn, 'helpful')">有帮助</el-button>
              <el-button size="small" :type="turn.feedback === 'unhelpful' ? 'warning' : 'default'" :disabled="busy" @click="rate(turn, 'unhelpful')">无帮助</el-button>
              <el-button size="small" @click="copyAnswer(turn.answer)"><Icon icon="ep:copy-document" />复制回答</el-button>
            </article>
            <div v-if="pendingQuestion" class="pending-turn" role="status"><div class="chat-user"><p class="chat-question">{{ pendingQuestion }}</p></div><p class="muted">正在检索知识库并生成回答，请稍候…</p></div>
            </div>
            <form class="chat-composer" @submit.prevent="sendTurn">
              <label class="question">问题
                <el-input v-model.trim="question" type="textarea" :autosize="{ minRows: 2, maxRows: 5 }" maxlength="500" show-word-limit :disabled="busy" placeholder="输入业务问题，写明品种、批次或资料名称" />
              </label>
              <el-button native-type="submit" type="primary" :loading="!!pendingQuestion" :disabled="busy || !question || selected === undefined"><Icon icon="ep:promotion" />发送</el-button>
            </form>
          </main>
        </div>
        <form v-else @submit.prevent="ask">
          <label class="question">问题
            <el-input v-model.trim="question" aria-label="问题" type="textarea" :rows="3" maxlength="500" />
          </label>
          <el-button native-type="submit" type="primary" :disabled="busy || !question">向知识库提问</el-button>
        </form>
        <section v-if="result" aria-label="问答结果">
          <h2>回答</h2>
          <p class="excerpt">{{ result.answer }}</p>
          <details v-for="source in result.sources" :key="source.reference">
            <summary>[{{ source.reference }}] {{ source.name }} · 第 {{ source.number }} 段</summary>
            <p class="excerpt">{{ source.excerpt }}</p>
          </details>
        </section>
      </div>
      <p v-if="activity" role="status">{{ activity }}</p>
    </section>
  </ContentWrap>
</template>

<script setup lang="ts">
import SeedPage from '@/views/SeedProduct/components/SeedPage.vue'
import SeedPanel from '@/views/SeedProduct/components/SeedPanel.vue'
import SeedMetric from '@/views/SeedProduct/components/SeedMetric.vue'
import { getAccessToken, getTenantId } from '@/utils/auth'
import { useUserStore } from '@/store/modules/user'
import { seedAccess, seedProductEnabled } from '@/router/seedProduct'

const route = useRoute()
const router = useRouter()
const chatKey = () => `seed-chat:${getTenantId()}:${user.user.id}`
function rememberChat() {
  if (!askOnly.value || selected.value === undefined) return
  try { localStorage.setItem(chatKey(), JSON.stringify({ library: selected.value, session: activeSession.value })) } catch { /* optional browser storage */ }
}
function rememberedChat(): { library?: number; session?: number } {
  try { return JSON.parse(localStorage.getItem(chatKey()) || '{}') || {} } catch { return {} }
}
const user = useUserStore()
const askOnly = computed(() => route.name === 'SeedAsk')
const canManage = computed(() => !seedProductEnabled || seedAccess(user.getRoles || []).manageKnowledge)

type Scope = 'PRIVATE'|'DEPARTMENT'|'TENANT'
const scopeNames:Record<Scope,string>={PRIVATE:'仅本人',DEPARTMENT:'部门共享',TENANT:'企业公共'}
const canPublish=computed(()=> (user.getRoles||[]).some(r=>['super_admin','seed_knowledge_admin'].includes(r)))
const sharedVisible=ref(false),sharedCurrent=ref<Item>(),sharedDocuments=ref<Item[]>([]),sharedQuestion=ref(''),sharedAnswer=ref<Answer>(),sharedReadError=ref(''),sharedBusy=ref(false)
type SharedTurn=Answer & {id:number;question:string;created_at:string}
const sharedHistory=ref<SharedTurn[]>([])
async function refreshSharedHistory(){if(!sharedCurrent.value)return;const epoch=sharedEpoch,id=sharedCurrent.value.id;sharedHistory.value=[];try{const rows=await request<SharedTurn[]>('/'+id+'/shared/history');if(epoch===sharedEpoch&&sharedVisible.value)sharedHistory.value=rows}catch(e){if(epoch===sharedEpoch){sharedAnswer.value=undefined;sharedDocuments.value=[];sharedReadError.value=e instanceof Error?e.message:'历史不可访问'}}}
let sharedEpoch=0
function clearShared(){sharedEpoch++;sharedHistory.value=[];sharedCurrent.value=undefined;sharedDocuments.value=[];sharedQuestion.value='';sharedAnswer.value=undefined;sharedReadError.value='';sharedBusy.value=false}
async function openShared(item:Item){clearShared();const epoch=sharedEpoch;sharedCurrent.value=item;sharedVisible.value=true;sharedBusy.value=true;try{const docs=await request<Item[]>('/'+item.id+'/shared/documents');if(epoch===sharedEpoch&&sharedVisible.value)sharedDocuments.value=docs;await refreshSharedHistory()}catch(e){if(epoch===sharedEpoch)sharedReadError.value=e instanceof Error?e.message:'读取失败'}finally{if(epoch===sharedEpoch)sharedBusy.value=false}}
async function askShared(){if(sharedBusy.value||!sharedCurrent.value||!sharedQuestion.value)return;const epoch=sharedEpoch,id=sharedCurrent.value.id;sharedBusy.value=true;sharedAnswer.value=undefined;sharedReadError.value='';try{const answer=await request<Answer>('/'+id+'/shared/ask',JSON.stringify({question:sharedQuestion.value}),'application/json');if(epoch===sharedEpoch&&sharedVisible.value)sharedAnswer.value=answer;await refreshSharedHistory()}catch(e){if(epoch===sharedEpoch){sharedReadError.value=e instanceof Error?e.message:'查询失败';sharedDocuments.value=[];sharedHistory.value=[]}}finally{if(epoch===sharedEpoch)sharedBusy.value=false}}
const sharingVisible=ref(false),sharingScope=ref<Scope>('PRIVATE'),sharedLibraries=ref<Item[]>([]),sharedError=ref('')
async function loadShared(){sharedError.value='';sharedLibraries.value=[];try{sharedLibraries.value=await request<Item[]>('/shared')}catch(e){sharedError.value=e instanceof Error?e.message:'共享列表不可用'}}
type SharingAudit={id:number;old_scope:Scope;new_scope:Scope;old_dept:number|null;new_dept:number|null;created_at:string}
const sharingAudit=ref<SharingAudit[]>([]),auditBusy=ref(false),auditError=ref('')
let auditEpoch=0
async function loadSharingAudit(){
 const id=selected.value,epoch=++auditEpoch
 sharingAudit.value=[];auditError.value='';auditBusy.value=true
 try{if(id===undefined)return;const rows=await request<SharingAudit[]>('/'+id+'/sharing-audit');if(epoch===auditEpoch&&selected.value===id&&sharingVisible.value)sharingAudit.value=rows}
 catch(e){if(epoch===auditEpoch)auditError.value=e instanceof Error?e.message:'审计记录不可用'}
 finally{if(epoch===auditEpoch)auditBusy.value=false}
}
function openSharing(){sharingScope.value=currentLibrary.value?.scope||'PRIVATE';sharingVisible.value=true;void loadSharingAudit()}
function saveSharing(){return run('正在更新共享权限…',async()=>{if(selected.value===undefined)return;const id=selected.value;const result=await request<{scope:Scope}>('/'+id+'/sharing',JSON.stringify({scope:sharingScope.value}),'application/json');const item=libraries.value.find(l=>l.id===id);if(item)item.scope=result.scope;sharingVisible.value=false;message.success('共享设置已更新')})}
type Item = { scope?:Scope; document_count?: number; id: number; name: string; category?: string; description?: string; chunks?: number; size_bytes?: number; created_at?: string | null }
type Answer = { answer: string; sources: { reference: number; number: number; name: string; excerpt: string }[] }
type Session = { id: number; title: string }
type Turn = Answer & { id: number; question: string; elapsed_ms: number; feedback: 'helpful' | 'unhelpful' | null }
const sessions = ref<Session[]>([])
const sessionKeyword = ref('')
const filteredSessions = computed(() => sessions.value.filter(s => s.title.toLowerCase().includes(sessionKeyword.value.trim().toLowerCase())))
const prompts = ['当前知识库包含哪些资料？', '请总结资料中的关键事实', '资料中有哪些批次或检测记录？']
const pendingQuestion = ref('')
const message = useMessage()
async function copyAnswer(answer: string) {
  try { await navigator.clipboard.writeText(answer); message.success('已复制回答') }
  catch { message.error('复制失败，请手动选择文本复制') }
}
const turns = ref<Turn[]>([])
const activeSession = ref<number>()
const chatScroll = ref<HTMLElement>()
watch(() => [activeSession.value, turns.value.length, pendingQuestion.value], async () => {
  await nextTick()
  if (chatScroll.value) chatScroll.value.scrollTop = chatScroll.value.scrollHeight
}, { flush: 'post' })
const libraries = ref<Item[]>([])
const assetDetail = ref(false)
const createVisible = ref(false)
const uploadVisible = ref(false)
const assetFileInput = ref<HTMLInputElement>()
const libraryKeyword = ref('')
const libraryCategory = ref('')
const visibleLibraries = computed(() => libraries.value.filter(item => (!libraryCategory.value || (item.category || '未分类') === libraryCategory.value) && (item.name + ' ' + (item.description || '')).toLowerCase().includes(libraryKeyword.value.trim().toLowerCase())))
function enterLibrary(id: number) {
  if (busy.value) return
  selected.value = id
  assetDetail.value = true
  keyword.value = ''
  return loadDocuments()
}
function goToAsk() { router.push({ path: '/ai-qa', query: { library: selected.value } }) }
const documents = ref<Item[]>([])
const selected = ref<number>()
const name = ref('')
const categories = ['未分类', '研发育种', '质量检测', '生产经营', '制度培训']
const category = ref(categories[0])
const description = ref('')
const keyword = ref('')
const currentLibrary = computed(() => libraries.value.find(item => item.id === selected.value))
const filteredDocuments = computed(() => documents.value.filter(doc => doc.name.toLowerCase().includes(keyword.value.toLowerCase())))
const question = ref('')
const fileInput = ref<HTMLInputElement>()
const activity = ref('')
const busy = computed(() => Boolean(activity.value))
const sessionExpired = ref(false)
const error = ref('')
const importStatus = ref('')
const result = ref<Answer>()

function relogin() {
  user.clearSession()
  window.location.assign('/login?redirect=' + encodeURIComponent(askOnly.value ? '/ai-qa' : '/d0-rag'))
}

async function request<T>(path: string, body?: BodyInit, contentType?: string): Promise<T> {
  const token = getAccessToken()
  const tenant = getTenantId()
  if (!token || !tenant) {
    sessionExpired.value = true
    throw new Error('请重新登录企业工作台后重试。')
  }
  const headers: Record<string, string> = {
    Authorization: 'Bearer ' + token,
    'tenant-id': String(tenant)
  }
  if (contentType) headers['Content-Type'] = contentType
  let response: Response
  try {
    response = await fetch('/d0-rag-api/libraries' + path, {
      method: body === undefined ? 'GET' : 'POST',
      headers,
      body
    })
  } catch {
    throw new Error('无法连接知识库服务，请稍后重试。')
  }
  if (response.status === 401) {
    sessionExpired.value = true
    throw new Error('登录已失效或当前租户不可访问，请重新登录。')
  }
  if (response.status === 502) {
    throw new Error('本地模型或系统服务暂不可用，请恢复服务后重试。')
  }
  if (!response.headers.get('content-type')?.includes('application/json')) {
    throw new Error('知识库服务响应异常，请稍后重试。')
  }
  const output = await response.json()
  if (!response.ok) throw new Error(output.error || '请求失败，请稍后重试。')
  return output
}

async function run(message: string, action: () => Promise<void>) {
  if (busy.value) return
  activity.value = message
  error.value = ''
  sessionExpired.value = false
  try {
    await action()
  } catch (cause) {
    error.value = cause instanceof Error ? cause.message : '请求失败'
  } finally {
    activity.value = ''
  }
}

async function refreshDocuments() {
  documents.value = await request<Item[]>('/' + selected.value + '/documents')
}

function loadDocuments() {
  result.value = undefined
  importStatus.value = ''
  documents.value = []
  if (!askOnly.value) return run('正在读取文档列表…', refreshDocuments)
  return run('正在加载会话…', async () => { await refreshSessions(); await restoreSession(); rememberChat() })
}

function sessionPath() { return '/' + selected.value + '/sessions' }
async function refreshSessions() {
  sessionKeyword.value = ''
  sessions.value = []
  turns.value = []
  activeSession.value = undefined
  question.value = ''
  sessions.value = await request<Session[]>(sessionPath())
}
async function restoreSession(preferred?: number) {
  const id = sessions.value.find(item => item.id === preferred)?.id ?? sessions.value[0]?.id
  if (id === undefined) return
  turns.value = await request<Turn[]>(sessionPath() + '/' + id)
  activeSession.value = id
}
async function createSession() {
  const session = await request<{ id: number }>(sessionPath(), '{}', 'application/json')
  activeSession.value = session.id
  rememberChat()
  turns.value = []
  sessions.value = await request<Session[]>(sessionPath())
}
function newSession() { return run('正在创建会话…', async () => { await createSession(); question.value = '' }) }
function openSession(id: number) {
  return run('正在读取历史…', async () => {
    const history = await request<Turn[]>(sessionPath() + '/' + id)
    activeSession.value = id
    rememberChat()
    turns.value = history
    question.value = ''
  })
}
function sendTurn() {
  if (!question.value.trim() || selected.value === undefined || busy.value) return
  return run('正在检索并生成回答…', async () => {
    if (activeSession.value === undefined) await createSession()
    pendingQuestion.value = question.value
    try {
      const turn = await request<Turn>(sessionPath() + '/' + activeSession.value + '/turns',
        JSON.stringify({ question: pendingQuestion.value }), 'application/json')
      turns.value.push(turn)
      question.value = ''
      sessions.value = await request<Session[]>(sessionPath())
    } finally { pendingQuestion.value = '' }
  })
}
function rate(turn: Turn, feedback: 'helpful' | 'unhelpful') {
  return run('正在保存反馈…', async () => {
    await request(sessionPath() + '/' + activeSession.value + '/turns/' + turn.id + '/feedback',
      JSON.stringify({ feedback }), 'application/json')
    turn.feedback = feedback
  })
}

function create() {
  if (!canManage.value || !name.value.trim() || busy.value) return
  return run('正在创建知识库…', async () => {
    const item = await request<{ id: number }>('', JSON.stringify({ name: name.value, category: category.value, description: description.value }), 'application/json')
    libraries.value = await request<Item[]>('')
    selected.value = item.id
    createVisible.value = false
    assetDetail.value = true
    name.value = ''
    category.value = categories[0]
    description.value = ''
    result.value = undefined
    importStatus.value = ''
    await refreshDocuments()
  })
}

function upload() {
  const input = !askOnly.value && seedProductEnabled ? assetFileInput.value : fileInput.value
  if (!canManage.value || selected.value === undefined || busy.value) return
  const file = input?.files?.[0]
  if (!file) { error.value = '请先选择文档'; return }
  if (!/\.(txt|md)$/i.test(file.name) || !file.size || file.size > 65536) { error.value = '请选择非空 TXT 或 Markdown 文件，最多 64 KiB'; return }
  return run('正在上传、解析并生成向量…', async () => {
    importStatus.value = ''
    const info = await request<{ chunks: number; dimensions: number }>(
      '/' + selected.value + '/documents?name=' + encodeURIComponent(file.name), file, 'application/octet-stream'
    )
    importStatus.value = '已入库：' + info.chunks + ' 个片段，' + info.dimensions + ' 维向量'
    if (input) input.value = ''
    uploadVisible.value = false
    await refreshDocuments()
    libraries.value = await request<Item[]>('')
  })
}

function ask() {
  return run('正在检索资料并等待本地模型回答…', async () => {
    result.value = undefined
    result.value = await request<Answer>(
      '/' + selected.value + '/ask', JSON.stringify({ question: question.value }), 'application/json'
    )
  })
}

function initialize() { return run('正在加载知识库…', async () => {
  libraries.value = await request<Item[]>('')
  if(!askOnly.value)await loadShared()
  const saved = askOnly.value ? rememberedChat() : {}
  const requested = Number(route.query.library ?? saved.library)
  selected.value = libraries.value.find((item) => item.id === requested)?.id ?? libraries.value[0]?.id
  if (selected.value !== undefined) {
    if (askOnly.value) {
      await refreshSessions()
      await restoreSession(Number(route.query.session ?? (saved.library === selected.value ? saved.session : undefined)))
      rememberChat()
    } else if (!seedProductEnabled) await refreshDocuments()
  }
}) }
onMounted(initialize)
watch(() => [route.name, route.query.library, route.query.session], async () => {
  if (route.name !== 'SeedAsk' && route.name !== 'SeedKnowledge') return
  if (busy.value) { await new Promise<void>(resolve => { const stop = watch(busy, value => { if (!value) { stop(); resolve() } }) }) }
  assetDetail.value = false
  await initialize()
})
</script>

<style scoped>
.rag-page { max-width: 76rem; margin: auto; color: var(--el-text-color-primary); }
form { margin: 1rem 0; display: flex; align-items: end; flex-wrap: wrap; gap: .75rem; }
label { display: grid; gap: .35rem; width: min(100%, 24rem); }
.question { width: min(100%, 36rem); }
li { margin-block: .35rem; }
details { padding: .6rem 0; border-bottom: 1px solid var(--el-border-color); }
summary { cursor: pointer; }
.excerpt { white-space: pre-wrap; }
.asset-stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 12px; margin: 16px 0; }
.asset-stats h2 { margin: 8px 0 0; }
.muted { color: var(--el-text-color-secondary); }
.asset-search { max-width: 300px; margin-bottom: 12px; }
.chat-layout { display: grid; grid-template-columns: minmax(150px, 220px) minmax(0, 1fr); gap: 20px; margin-top: 20px; }
.chat-history { display: flex; flex-direction: column; gap: 8px; }
.chat-history :deep(.el-button) { margin: 0; overflow: hidden; justify-content: flex-start; }
.chat-main { min-width: 0; }
.chat-turn { border-bottom: 1px solid var(--el-border-color); padding: 12px 0; overflow-wrap: anywhere; }
.chat-question { background: var(--el-fill-color-light); padding: 12px; border-radius: 8px; white-space: pre-wrap; }
@media (max-width: 700px) { .chat-layout { grid-template-columns: 1fr; } }
.chat-page { max-width: none; }
.chat-page .chat-layout { height: max(440px, calc(100vh - 300px)); gap: 0; border: 1px solid var(--el-border-color); border-radius: 12px; overflow: hidden; }
.chat-history { padding: 16px; background: var(--el-fill-color-light); overflow-y: auto; border-right: 1px solid var(--el-border-color); }
.chat-history h3 { font-size: 13px; color: var(--el-text-color-secondary); margin: 12px 0 4px; }
.chat-main { display: flex; flex-direction: column; min-height: 0; background: var(--el-bg-color); }
.chat-scroll { flex: 1; min-height: 0; overflow-y: auto; padding: 20px clamp(16px, 4vw, 64px); }
.chat-welcome { text-align: center; padding: 48px 12px; }
.chat-user { display: flex; justify-content: flex-end; }
.chat-question { max-width: 85%; background: var(--el-color-primary-light-9); }
.answer-label { font-weight: 600; margin: 12px 0; color: var(--el-color-primary); }
.chat-composer { flex-shrink: 0; margin: 0; padding: 16px; border-top: 1px solid var(--el-border-color); }
.chat-composer .question { flex: 1; width: auto; min-width: 0; }
.chat-turn .excerpt { line-height: 1.8; }
@media (max-width: 700px) { .chat-page .chat-layout { height: auto; } .chat-history { max-height: 180px; } .chat-scroll { min-height: 300px; max-height: 60vh; } }
.chat-page .chat-layout { grid-template-columns: minmax(200px, 260px) minmax(0,1fr); }
.chat-heading { display:flex; justify-content:space-between; align-items:center; gap:12px; padding:16px 20px; border-bottom:1px solid var(--el-border-color-light); }
.chat-heading p { margin:4px 0 0; font-size:13px; }
.session-title { overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.chat-history :deep(.el-button) { width:100%; min-height:36px; }
.chat-turn { padding:20px 0; }
.chat-turn details { background:var(--el-fill-color-light); border:1px solid var(--el-border-color-light); border-radius:8px; padding:12px; margin:8px 0; }
.source-label { font-size:13px; font-weight:600; }
.suggestions { display:flex; flex-wrap:wrap; justify-content:center; gap:8px; margin-top:24px; }
.suggestions :deep(.el-button) { margin:0; white-space:normal; height:auto; min-height:36px; }
.chat-composer { align-items:center; }
.chat-composer :deep(.el-textarea__inner) { border-radius:8px; padding:12px; }
@media (max-width:700px) { .chat-page .chat-layout { grid-template-columns:1fr; } }
.asset-toolbar { display:flex; flex-wrap:wrap; gap:12px; margin-bottom:20px; }
.asset-toolbar > * { max-width:280px; }
.library-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(min(100%,260px),1fr)); gap:16px; }
.library-title { display:flex; align-items:center; gap:10px; font-size:17px; margin-bottom:12px; overflow-wrap:anywhere; }
.library-description { color:var(--el-text-color-secondary); min-height:44px; overflow-wrap:anywhere; }
.library-footer { display:flex; align-items:center; justify-content:space-between; gap:8px; border-top:1px solid var(--el-border-color-light); padding-top:12px; font-size:13px; }
</style>