import { ref, reactive, markRaw, toRefs } from 'vue'
import { getDicts } from '@/api/system/dict/data'
import useDictStore from '@/store/modules/dict'

const dictTypeMap = {
  gender: 'sys_user_sex',
  health_status: 'nursing_health_status',
  check_in_status: 'nursing_check_in_status',
  nursing_level: 'nursing_level',
  family_relation: 'nursing_family_relation',
  audit_status: 'sys_audit_status',
  reservation_status: 'nursing_reservation_status',
  reservation_type: 'nursing_reservation_type',
  bed_status: 'nursing_bed_status',
  bed_monitor_status: 'nursing_bed_monitor_status',
  room_status: 'nursing_room_status',
  room_type: 'nursing_room_type',
  plan_status: 'nursing_plan_status',
  yes_no: 'sys_yes_no',
  execute_cycle: 'nursing_execute_cycle',
  alert_level: 'nursing_alert_level',
  alert_type: 'nursing_alert_type',
  alert_status: 'nursing_alert_status',
  contract_status: 'nursing_contract_status',
  serve_type: 'nursing_serve_type',
  serve_status: 'nursing_serve_status',
  arrange_status: 'nursing_arrange_status',
  device_bind_status: 'nursing_device_bind_status',
  device_online_status: 'nursing_device_online_status',
  device_type: 'nursing_device_type'
}

export function useNursingDict(...args) {
  const dictStore = useDictStore()
  const result = {}
  args.forEach(dictName => {
    const dictType = dictTypeMap[dictName] || dictName
    const dictRef = ref([])
    result[dictName] = dictRef
    
    const dicts = dictStore.getDict(dictType)
    if (dicts && dicts.length > 0) {
      dictRef.value = [...dicts]
    } else {
      getDicts(dictType).then(resp => {
        const seen = new Set()
        const options = resp.data
          .filter(p => {
            if (seen.has(p.dictValue)) return false
            seen.add(p.dictValue)
            return true
          })
          .map(p => ({ 
            label: p.dictLabel, 
            value: p.dictValue, 
            elTagType: p.listClass, 
            elTagClass: p.cssClass 
          }))
        dictRef.value = options
        dictStore.setDict(dictType, options)
      }).catch(error => {
        console.warn(`Failed to load dict ${dictType}:`, error)
        dictRef.value = []
      })
    }
  })
  return result
}

export function getDictLabel(dictName, value) {
  const dictStore = useDictStore()
  const dictType = dictTypeMap[dictName] || dictName
  const dicts = dictStore.getDict(dictType)
  if (dicts && dicts.length > 0) {
    const item = dicts.find(opt => String(opt.value) === String(value))
    return item ? item.label : '未知'
  }
  return '未知'
}

export function getDictTagType(dictName, value) {
  const dictStore = useDictStore()
  const dictType = dictTypeMap[dictName] || dictName
  const dicts = dictStore.getDict(dictType)
  if (dicts && dicts.length > 0) {
    const item = dicts.find(opt => String(opt.value) === String(value))
    return item ? (item.elTagType || item.tagType || 'info') : 'info'
  }
  return 'info'
}

export async function loadNursingDict(dictName) {
  const dictStore = useDictStore()
  const dictType = dictTypeMap[dictName] || dictName
  const dicts = dictStore.getDict(dictType)
  if (dicts && dicts.length > 0) {
    return dicts
  }
  const resp = await getDicts(dictType)
  const seen = new Set()
  const options = resp.data
    .filter(p => {
      if (seen.has(p.dictValue)) return false
      seen.add(p.dictValue)
      return true
    })
    .map(p => ({
      label: p.dictLabel,
      value: p.dictValue,
      tagType: p.listClass,
      elTagType: p.listClass,
      elTagClass: p.cssClass
    }))
  dictStore.setDict(dictType, options)
  return options
}