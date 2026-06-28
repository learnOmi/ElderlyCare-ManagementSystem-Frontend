import useNursingStore from '@/store/modules/nursing'

export function useNursingDict(...args) {
  const nursingStore = useNursingStore()
  const res = ref({})
  return (() => {
    args.forEach((dictType) => {
      res.value[dictType] = nursingStore.getDictOptions(dictType)
    })
    return toRefs(res.value)
  })()
}

export function getDictLabel(dictName, value) {
  const nursingStore = useNursingStore()
  return nursingStore.getDictLabel(dictName, value)
}

export function getDictTagType(dictName, value) {
  const nursingStore = useNursingStore()
  return nursingStore.getDictTagType(dictName, value)
}
