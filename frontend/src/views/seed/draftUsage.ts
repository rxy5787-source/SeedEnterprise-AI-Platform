import {ref} from 'vue'
import request from '@/config/axios'
export function useDraftUsage(){
 const executionId=ref('')
 let baseline:Record<string,string>={}
 function reset(){executionId.value='';baseline={}}
 function capture(id:string,fields:Record<string,string>){reset();if(/^\d+$/.test(id)&&Object.keys(fields).length){executionId.value=id;baseline={...fields}}}
 async function report(decision:'CONFIRMED'|'DISCARDED',final:Record<string,string>={}){
  const id=executionId.value;if(!id)return
  const keys=Object.keys(baseline)
  await request.post({url:'/seed/skill-executions/'+id+'/usage',data:{decision,appliedFields:decision==='CONFIRMED'?keys.length:0,modifiedFields:decision==='CONFIRMED'?keys.filter(k=>final[k]!==baseline[k]).length:0}})
  if(executionId.value===id)reset()
 }
 return {executionId,reset,capture,report}
}
