<template>
 <div>
  <el-button :loading="busy" @click="load(false)">查询本部门调度任务</el-button>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <el-table :data="rows" empty-text="暂无调度任务">
   <el-table-column prop="action" label="任务"/>
   <el-table-column prop="biz_id" label="业务编号"/>
   <el-table-column prop="status" label="状态"/>
   <el-table-column prop="assignee_id" label="办理人编号"/>
   <el-table-column label="操作"><template #default="{row}">
    <el-button :disabled="busy" @click="prepare(row)">{{row.status==='OPEN'?'指派':'退回待领取'}}</el-button>
   </template></el-table-column>
  </el-table>
  <el-button v-if="cursor" :disabled="busy" @click="load(true)">加载更多</el-button>
  <el-dialog v-model="visible" title="任务调度" width="min(500px,95vw)">
   <el-select v-if="selected?.status==='OPEN'" v-model="assignee" placeholder="选择合格员工" filterable>
    <el-option v-for="c in candidates" :key="c.id" :label="c.name+' ('+c.id+')'" :value="c.id"/>
   </el-select>
   <el-input v-model="reason" type="textarea" maxlength="1000" placeholder="填写调度原因"/>
   <template #footer><el-button @click="visible=false">取消</el-button><el-button type="primary" :loading="busy" :disabled="!reason.trim()||(selected?.status==='OPEN'&&!assignee)" @click="submit">确认</el-button></template>
  </el-dialog>
 </div>
</template>
<script setup lang="ts">
import {ref} from 'vue'
import request from '@/config/axios'
import {ElMessage} from 'element-plus'
type Row={id:string;biz_id:string;action:string;status:string;version:number;assignee_id?:string}
const rows=ref<Row[]>([]),cursor=ref<string|null>(null),busy=ref(false),error=ref('')
const selected=ref<Row>(),visible=ref(false),reason=ref(''),assignee=ref('')
const candidates=ref<{id:string;name:string}[]>([])
async function load(append:boolean){
 if(busy.value)return
 busy.value=true;error.value=''
 try{const r=await request.get<{items:Row[];nextCursor:string|null}>({url:'/seed/tasks/dispatch/page',params:{...(append&&cursor.value?{before:cursor.value}:{})}});rows.value=append?[...rows.value,...r.items]:r.items;cursor.value=r.nextCursor}
 catch{rows.value=[];cursor.value=null;error.value='无法读取调度任务，请确认部门及调度权限。'}
 finally{busy.value=false}
}
async function prepare(row:Row){
 if(busy.value)return
 busy.value=true;selected.value=row;reason.value='';assignee.value='';candidates.value=[]
 try{if(row.status==='OPEN')candidates.value=await request.get({url:'/seed/tasks/'+row.id+'/candidates'});visible.value=true}
 catch{ElMessage.error('无法查询候选员工')}
 finally{busy.value=false}
}
async function submit(){
 const row=selected.value
 if(!row||busy.value||!reason.value.trim()||(row.status==='OPEN'&&!assignee.value))return
 busy.value=true
 try{await request.post({url:'/seed/tasks/'+row.id+(row.status==='OPEN'?'/assign':'/transfer'),data:{expectedVersion:row.version,reason:reason.value.trim(),...(row.status==='OPEN'?{assigneeId:assignee.value}:{})}});visible.value=false;ElMessage.success('调度成功')}
 catch{ElMessage.error('调度失败，请刷新任务状态');visible.value=false}
 finally{busy.value=false;await load(false)}
}
</script>
