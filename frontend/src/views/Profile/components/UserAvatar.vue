<template>
  <div class="change-avatar">
    <CropperAvatar
      ref="cropperRef"
      :showBtn="false"
      :deferSuccess="true"
      :value="img"
      width="120px"
      @change="handelUpload"
    />
  </div>
</template>
<script lang="ts" setup>
import { propTypes } from '@/utils/propTypes'
import { updateUserProfile } from '@/api/system/user/profile'
import { CropperAvatar } from '@/components/Cropper'
import { getSessionEpoch, isCurrentSession, useUserStore } from '@/store/modules/user'
import { useUpload } from '@/components/UploadFile/src/useUpload'
import { UploadRequestOptions } from 'element-plus/es/components/upload/src/upload'
import { generateUUID } from '@/utils'

defineOptions({ name: 'UserAvatar' })

defineProps({
  img: propTypes.string.def('')
})

const userStore = useUserStore()

const cropperRef = ref()
const message = useMessage()
const saving = ref(false)
const handelUpload = async ({ data }) => {
  if (saving.value) return
  saving.value = true
  const epoch = getSessionEpoch()
  let stage = '上传头像'
  try {
  const { httpRequest } = useUpload('avatars', { waitForFileRecord: true })
  // 裁剪结果为 PNG Blob，包装为带唯一文件名的 File，避免同日同名的头像相互覆盖
  const file = new File([data], `avatar_${generateUUID()}.png`, { type: data.type })
  const avatar = (
    (await httpRequest({
      file,
      filename: file.name
    } as UploadRequestOptions)) as unknown as { data: string }
  ).data
  if (!avatar || typeof avatar !== 'string') throw new Error('头像地址无效')
  if (!isCurrentSession(epoch)) return
  stage = '保存个人资料'
  await updateUserProfile({ avatar })
  if (!isCurrentSession(epoch)) return

  // 关闭弹窗，并更新 userStore
  stage = '同步头像显示'
  await userStore.setUserAvatarAction(avatar)
  cropperRef.value?.close()
  message.success('头像已保存')
  } catch {
    if (isCurrentSession(epoch)) message.error(stage + '失败，请重试；若持续失败，请联系管理员检查对应服务。')
  } finally {
    saving.value = false
  }
}
</script>

<style lang="scss" scoped>
.change-avatar {
  img {
    display: block;
    margin-bottom: 15px;
    border-radius: 50%;
  }
}
</style>
