<template>
 <el-select :model-value="modelValue" :loading="busy" :disabled="busy||!targetAction" filterable clearable placeholder="选择授权部门" @update:model-value="emit('update:modelValue',String($event||''))">
  <el-option v-for="d in options" :key="d.id" :label="d.name" :value="d.id"/>
 </el-select>
 <div v-if="error" role="alert">{{error}}</div>
 <el-button v-if="error" link @click="load">重新查询</el-button>
</template>
<script setup lang="ts">
import {ref,watch,onBeforeUnmount} from 'vue'
import request from '@/config/axios'
const props=defineProps<{modelValue:string;initiatingAction:string;targetAction:string}>()
const emit=defineEmits<{(e:'update:modelValue',v:string):void}>()
const options=ref<{id:string;name:string}[]>([]),busy=ref(false),error=ref('')
let epoch=0
async function load(){
 const id=++epoch
 options.value=[];error.value='';busy.value=false;emit('update:modelValue','')
 if(!props.initiatingAction||!props.targetAction)return
 busy.value=true
 try{
  const rows=await request.get<{id:string;name:string}[]>({url:'/seed/department-routes/destinations',params:{initiatingAction:props.initiatingAction,targetAction:props.targetAction}})
  if(id!==epoch)return
  options.value=rows
  if(!rows.length)error.value='暂无可用目标部门。请调度员检查发起部门的流转规则、目标部门及具备下一操作权限的启用员工。'
 }catch{if(id===epoch)error.value='无法查询授权部门，请重试。'}
 finally{if(id===epoch)busy.value=false}
}
watch(()=>[props.initiatingAction,props.targetAction],load,{immediate:true})
onBeforeUnmount(()=>{epoch++})
</script>
