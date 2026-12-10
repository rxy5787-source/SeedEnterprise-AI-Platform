<template>
 <el-form v-if="supported" label-position="top">
  <h3>办理任务</h3>
  <el-form-item v-if="choices.length" label="处理决定"><el-select v-model="decision"><el-option v-for="c in choices" :key="c" :value="c" :label="labels[c]"/></el-select></el-form-item>
  <el-form-item v-if="choices.length" label="处理意见"><el-input v-model="reason" type="textarea"/></el-form-item>
  <template v-if="task.action==='harvest:complete'">
   <el-form-item label="收获批次编号"><el-input v-model="batchNo" maxlength="64"/></el-form-item>
   <el-form-item label="收获数量（kg）"><el-input v-model="quantity"/></el-form-item>
   <el-form-item label="收获日期"><el-date-picker v-model="harvestDate" value-format="YYYY-MM-DD"/></el-form-item>
   <div v-for="(f,i) in records" :key="i">
    <el-input v-model="f.recordType" placeholder="田间记录类型" maxlength="32"/>
    <el-date-picker v-model="f.occurredAt" type="datetime" value-format="YYYY-MM-DDTHH:mm:ss"/>
    <el-input v-model="f.description" type="textarea" placeholder="实际生产活动" maxlength="4000"/>
    <el-button link @click="records.splice(i,1)">移除</el-button>
   </div>
   <el-button :disabled="records.length>=200" @click="records.push(blank())">添加田间记录</el-button>
  </template>
  <el-form-item v-if="task.action==='exception:handle'" label="处置方案"><el-input v-model="disposition" type="textarea"/></el-form-item>
  <el-form-item v-if="deptField" label="后续处理部门ID"><el-input v-model="dept"/></el-form-item>
  <el-alert v-if="error" :title="error" type="warning" :closable="false"/>
  <el-button type="primary" :loading="saving" @click="save">提交处理结果</el-button>
 </el-form>
</template>
<script setup lang="ts">
import {ref,computed} from 'vue'
import {businessWrite} from '@/api/seed/business'
import type {SeedTask,BusinessRow} from '@/api/seed/business'
const props=defineProps<{task:SeedTask;detail:BusinessRow}>()
const emit=defineEmits<{(e:'completed'):void}>()
const decision=ref(''),reason=ref(''),dept=ref(''),batchNo=ref(''),quantity=ref(''),harvestDate=ref(''),disposition=ref('')
const blank=()=>({recordType:'',occurredAt:'',description:''})
const records=ref([blank()]),saving=ref(false),error=ref('')
const a=computed(()=>props.task.action)
const supported=computed(()=>['plan:review','harvest:complete','report:review','exception:handle','exception:decide'].includes(a.value))
const labels:Record<string,string>={approve:'通过',return:'退回',reject:'不合格隔离',retest:'重新检验',terminate:'终止批次'}
const choices=computed(()=>a.value==='plan:review'?['approve','return']:a.value==='report:review'?['return',...(props.detail.rule_result==='PASS'?['approve']:props.detail.rule_result==='FAIL'?['reject']:[])]:a.value==='exception:decide'?['retest','terminate']:[])
const deptField=computed(()=>a.value==='harvest:complete'?'processingDeptId':a.value==='report:review'?'nextDeptId':a.value==='exception:handle'?'reviewerDeptId':a.value==='exception:decide'&&decision.value==='retest'?'qualityDeptId':'')
let previous='',key=''
async function save(){
 if(saving.value)return
 error.value=''
 const t=props.task,d=decision.value
 if(t.status!=='CLAIMED'||props.detail.version===undefined||(choices.value.length&&!choices.value.includes(d))||(['return','reject','retest','terminate'].includes(d)&&!reason.value.trim())||(deptField.value&&!/^[1-9]\d*$/.test(dept.value))){error.value='请检查决定、处理意见、部门和业务版本';return}
 const data:Record<string,unknown>={expectedVersion:props.detail.version,taskId:t.id,taskVersion:t.version}
 let path=''
 switch(a.value){
 case 'plan:review':path='plans/'+t.biz_id+'/review';Object.assign(data,{decision:d,reason:reason.value});break
 case 'report:review':path='reports/'+t.biz_id+'/review';Object.assign(data,{decision:d,reason:reason.value});break
 case 'exception:handle':if(!disposition.value.trim()){error.value='请填写处置方案';return}path='exceptions/'+t.biz_id+'/handle';data.disposition=disposition.value;break
 case 'exception:decide':path='exceptions/'+t.biz_id+'/decide';Object.assign(data,{decision:d,reason:reason.value,qualityDeptId:'0'});break
 case 'harvest:complete':
  if(!batchNo.value.trim()||!/^\d{1,15}(\.\d{1,3})?$/.test(quantity.value)||Number(quantity.value)<=0||!harvestDate.value||!records.value.length||records.value.some(r=>!r.recordType.trim()||!r.occurredAt||r.occurredAt.slice(0,10)>harvestDate.value||!r.description.trim())){error.value='请填写有效收获信息及田间记录';return}
  path='plans/'+t.biz_id+'/harvest';Object.assign(data,{batchNo:batchNo.value,quantity:quantity.value,harvestDate:harvestDate.value,fieldRecords:records.value});break
 default:return
 }
 if(deptField.value)data[deptField.value]=dept.value
 const payload=JSON.stringify([path,data]);if(payload!==previous){previous=payload;key=crypto.randomUUID()}
 saving.value=true
 try{await businessWrite(path,data,key);emit('completed')}catch{error.value='提交失败，请检查权限及版本；相同内容重试沿用请求编号。'}finally{saving.value=false}
}
</script>
