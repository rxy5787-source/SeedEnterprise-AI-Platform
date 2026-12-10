export type AssistantDraft={executionId:string;draftExecutionId?:string;fields:Record<string,unknown>;missing:string[];issues:string[]}
type Handoff={skill:string;businessId?:string;taskId?:string;draft:AssistantDraft;expires:number}
let pending:Handoff|undefined
export function stageDraft(skill:string,draft:AssistantDraft,businessId?:string,taskId?:string){
 pending={skill,businessId,taskId,draft:JSON.parse(JSON.stringify(draft)),expires:Date.now()+60000}
}
export function takeDraft(skill:string,businessId?:string,taskId?:string){
 const item=pending;pending=undefined
 if(item&&item.expires>=Date.now()&&item.skill===skill&&item.businessId===businessId&&item.taskId===taskId)return item.draft
}
export function clearHandoff(){pending=undefined}
