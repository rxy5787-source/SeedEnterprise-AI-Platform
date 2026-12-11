<template>
 <div>
 <el-button :loading="busy" @click="load">查询部门规则</el-button>
 <el-button :disabled="busy" @click="preview">预览缺失规则初始化</el-button>
 <el-dialog v-model="previewVisible" title="当前部门规则初始化" append-to-body>
 <p>仅补充当前部门缺失且目标唯一的规则，已有规则（包括停用规则）保持不变。</p>
 <el-table :data="suggestions"><el-table-column label="流转环节"><template #default="{row}">{{actionLabels[row.source]||row.source}} → {{actionLabels[row.target]||row.target}}</template></el-table-column><el-table-column prop="departmentName" label="建议目标部门"/><el-table-column label="状态"><template #default="{row}">{{suggestionLabels[row.status]||row.status}}</template></el-table-column></el-table>
 <template #footer><el-button :disabled="busy" @click="previewVisible=false">取消</el-button><el-button type="primary" :loading="busy" :disabled="!suggestions.some(s=>s.status==='READY')" @click="initialize">确认补充缺失规则</el-button></template>
 </el-dialog>
 <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
 <el-alert title="请提前配置完整业务链路。目标部门必须有具备下一操作权限的启用员工；配置仅影响后续任务，不会自动迁移已有任务。" type="info" :closable="false"/>
 <el-form label-position="top">
 <el-form-item label="当前操作"><el-select v-model="source" @change="target=''"><el-option v-for="k in Object.keys(edges)" :key="k" :label="actionLabels[k]||k" :value="k"/></el-select></el-form-item>
 <el-form-item label="下一操作"><el-select v-model="target"><el-option v-for="k in edges[source]||[]" :key="k" :label="actionLabels[k]||k" :value="k"/></el-select></el-form-item>
 <el-form-item label="目标部门"><el-select :loading="checking" v-model="dept" filterable><el-option v-for="d in eligibleDepartments" :key="d.id" :label="d.name" :value="d.id"/></el-select></el-form-item>
 <el-button :disabled="busy||checking||!source||!target||!dept||!eligibleDepartments.some(d=>d.id===dept)" @click="save(source,target,dept,true)">启用规则</el-button>
 <el-alert v-if="target&&!checking&&!eligibleDepartments.length" :title="eligibilityError||'没有具备下一操作权限的启用员工，请先配置人员角色和部门。'" type="warning" :closable="false"/>
 </el-form>
 <el-table :data="coverage" class="mb-4"><el-table-column prop="label" label="业务流转检查"/><el-table-column label="配置状态"><template #default="{row}">{{row.count ? `已启用 ${row.count} 条规则（人员权限待核实）` : "尚未配置启用规则"}}</template></el-table-column><el-table-column label="操作"><template #default="{row}"><el-button link :disabled="busy" @click="source=row.source;target=row.target;dept=''">配置此环节</el-button></template></el-table-column></el-table>
 <el-table :data="rows">
 <el-table-column label="当前操作"><template #default="{row}">{{actionLabels[row.initiating_action]||row.initiating_action}}</template></el-table-column>
 <el-table-column label="下一操作"><template #default="{row}">{{actionLabels[row.target_action]||row.target_action}}</template></el-table-column>
 <el-table-column label="目标部门"><template #default="{row}">{{departments.find(d=>d.id===row.target_dept_id)?.name||row.target_dept_id}}</template></el-table-column>
 <el-table-column label="状态"><template #default="{row}">{{row.enabled?'启用':'停用'}}</template></el-table-column>
 <el-table-column label="操作"><template #default="{row}"><el-button :disabled="busy" @click="save(row.initiating_action,row.target_action,row.target_dept_id,!row.enabled)">{{row.enabled?'停用':'启用'}}</el-button></template></el-table-column>
 </el-table>
 </div>
</template>
<script setup lang="ts">
import {ref,onMounted,computed,watch} from 'vue'
import request from '@/config/axios'
import {ElMessageBox,ElMessage} from 'element-plus'
const actionLabels:Record<string,string>={'plan:submit':'提交生产计划','plan:review':'生产计划审批','harvest:complete':'收获登记','processing:complete':'加工登记','report:submit':'质量检验','report:review':'质量审核','receipt:confirm':'仓储入库','exception:handle':'异常处置','exception:decide':'处置决策'}
const edges:Record<string,string[]>={'plan:submit':['plan:review'],'plan:review':['harvest:complete'],'harvest:complete':['processing:complete'],'processing:complete':['report:submit'],'report:submit':['report:review'],'report:review':['receipt:confirm','exception:handle','report:submit'],'exception:handle':['exception:decide'],'exception:decide':['report:submit']}
type Rule={initiating_action:string;target_action:string;target_dept_id:string;enabled:number|boolean}
const rows=ref<Rule[]>([]),departments=ref<{id:string;name:string}[]>([])
const source=ref(''),target=ref(''),dept=ref(''),busy=ref(false),error=ref('')
const eligibleDepartments=ref<{id:string;name:string}[]>([]),checking=ref(false),eligibilityError=ref('')
let checkToken=0
watch(target,async t=>{
 const token=++checkToken;dept.value='';eligibleDepartments.value=[];eligibilityError.value='';checking.value=!!t
 if(!t)return
 try{const result=await request.get<{id:string;name:string}[]>({url:'/seed/department-routes/eligible-departments',params:{targetAction:t}});if(token===checkToken)eligibleDepartments.value=result}
 catch{if(token===checkToken)eligibilityError.value='人员权限检查失败，请刷新后重试'}
 finally{if(token===checkToken)checking.value=false}
})
const coverage=computed(()=>Object.entries(edges).flatMap(([s,targets])=>targets.map(t=>({source:s,target:t,label:`${actionLabels[s]||s} → ${actionLabels[t]||t}`,count:rows.value.filter(r=>r.initiating_action===s&&r.target_action===t&&!!r.enabled).length}))))
async function load(){
 if(busy.value)return
 busy.value=true;error.value=''
 try{const [r,d]=await Promise.all([request.get<Rule[]>({url:'/seed/department-routes'}),request.get<{id:string;name:string}[]>({url:'/seed/department-routes/departments'})]);rows.value=r;departments.value=d}
 catch{rows.value=[];departments.value=[];error.value='无法读取配置，请确认调度权限及V023迁移。'}
 finally{busy.value=false}
}
type Suggestion={source:string;target:string;departmentId:string|null;departmentName:string|null;status:string}
const suggestions=ref<Suggestion[]>([]),previewVisible=ref(false)
const suggestionLabels:Record<string,string>={READY:'可补充',EXISTING:'已有配置，保留',NO_CANDIDATE:'缺少合格人员',AMBIGUOUS:'多个候选部门，需手动选择'}
async function preview(){
 if(busy.value)return
 busy.value=true
 try{suggestions.value=await request.get<Suggestion[]>({url:'/seed/department-routes/suggestions'});previewVisible.value=true}
 catch{ElMessage.error('初始化预览失败')}
 finally{busy.value=false}
}
async function initialize(){
 if(busy.value)return
 busy.value=true
 try{const data=suggestions.value.filter(s=>s.status==='READY').map(s=>({initiatingAction:s.source,targetAction:s.target,targetDeptId:s.departmentId,enabled:true}));const count=await request.post<number>({url:'/seed/department-routes/initialize',data});ElMessage.success('已补充 '+count+' 条规则');previewVisible.value=false}
 catch{ElMessage.error('初始化失败，请重新预览')}
 finally{busy.value=false;await load()}
}
onMounted(load)
async function save(s:string,t:string,d:string,enabled:boolean){
 if(busy.value)return
 busy.value=true
 try{await ElMessageBox.confirm('确认'+(enabled?'启用':'停用')+'此流转规则？将影响后续任务创建。','部门流转配置')
 await request.post({url:'/seed/department-routes',data:{initiatingAction:s,targetAction:t,targetDeptId:d,enabled}});ElMessage.success('规则已保存')}
 catch(e){if(e!=='cancel'&&e!=='close')ElMessage.error('规则保存失败')}
 finally{busy.value=false;await load()}
}
</script>
