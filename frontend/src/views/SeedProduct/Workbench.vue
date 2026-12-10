<template>
  <div class="workbench">
    <header class="hero">
      <h1>企业工作台</h1>
      <p>管理种业资料，向知识库提问，并追溯回答依据。</p>
    </header>
    <section class="workspace" aria-label="开始使用">
      <article>
        <Icon icon="ep:collection" class="tile-icon" />
        <h2>知识资产中心</h2>
        <p>查看知识库和已索引文档。知识管理员可上传种业资料。</p>
        <RouterLink to="/d0-rag">进入知识资产中心 <span aria-hidden="true">→</span></RouterLink>
      </article>
      <article>
        <Icon icon="ep:chat-dot-round" class="tile-icon" />
        <h2>AI智能问答</h2>
        <p>选择现有知识库，使用本地模型提问并核对原文。</p>
        <RouterLink to="/ai-qa">开始提问 <span aria-hidden="true">→</span></RouterLink>
      </article>
      <article>
        <Icon icon="ep:briefcase" class="tile-icon" />
        <h2>业务智能助手</h2>
        <p>面向种业研发、质量和经营场景的资料查询助手。</p>
        <RouterLink to="/business-assistants">进入业务智能助手 <span aria-hidden="true">→</span></RouterLink>
      </article>
    </section>
  </div>
</template>

<style scoped>
.workbench { max-width: 78rem; margin: 0 auto; padding: 1rem; color: var(--el-text-color-primary); }
.hero { border: 1px solid #dcebe0; background: linear-gradient(105deg, #eef7ee, #f8fbf7); padding: clamp(1.5rem, 5vw, 3.5rem); border-radius: 1rem; color: #143f2a; }
h1 { font-size: clamp(1.7rem, 3.5vw, 2.5rem); margin: 0 0 .75rem; }
p { line-height: 1.65; }
.hero p { margin: 0; }
.workspace { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 16rem), 1fr)); gap: 1rem; margin-top: 1rem; }
article { border: 1px solid var(--el-border-color-light); border-radius: .8rem; background: var(--el-bg-color); padding: 1.25rem; display: flex; flex-direction: column; align-items: start; }
article h2 { font-size: 1.15rem; margin-bottom: 0; }
article p { flex: 1; color: var(--el-text-color-regular); }
.tile-icon { padding: .55rem; font-size: 1.25rem; border-radius: .55rem; background: #eaf5ed; color: #237249; }
a { font-weight: 600; color: var(--el-color-primary); }
</style>
