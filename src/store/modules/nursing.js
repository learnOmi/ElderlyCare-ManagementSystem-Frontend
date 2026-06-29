import { defineStore } from 'pinia'
import { getDicts } from '@/api/system/dict/data'

const dictTypeMap = {
  genderOptions: 'sys_user_sex',
  healthStatusOptions: 'nursing_health_status',
  checkInStatusOptions: 'nursing_check_in_status',
  nursingLevelOptions: 'nursing_level',
  familyRelationOptions: 'nursing_family_relation',
  auditStatusOptions: 'sys_audit_status',
  reservationStatusOptions: 'nursing_reservation_status',
  reservationTypeOptions: 'nursing_reservation_type',
  bedStatusOptions: 'nursing_bed_status',
  roomStatusOptions: 'nursing_room_status',
  roomTypeOptions: 'nursing_room_type',
  planStatusOptions: 'sys_normal_disable',
  yesNoOptions: 'sys_yes_no'
}

const useNursingStore = defineStore('nursing', {
  state: () => ({
    genderOptions: [],
    healthStatusOptions: [],
    checkInStatusOptions: [],
    nursingLevelOptions: [],
    familyRelationOptions: [],
    auditStatusOptions: [],
    reservationStatusOptions: [],
    reservationTypeOptions: [],
    bedStatusOptions: [],
    roomStatusOptions: [],
    roomTypeOptions: [],
    planStatusOptions: [],
    yesNoOptions: [],
    // Map 缓存：O(1) 字典值查找，避免线性遍历
    dictMaps: {}
  }),
  actions: {
    async loadDict(dictName) {
      const dictType = dictTypeMap[dictName]
      if (!dictType) return []
      if (this[dictName] && this[dictName].length > 0) {
        // 确保 Map 缓存已构建
        if (!this.dictMaps[dictName]) {
          this.buildDictMap(dictName)
        }
        return this[dictName]
      }
      try {
        const resp = await getDicts(dictType)
        this[dictName] = resp.data.map(p => ({
          label: p.dictLabel,
          value: p.dictValue,
          tagType: p.listClass,
          elTagType: p.listClass,
          elTagClass: p.cssClass
        }))
        // 构建 Map 缓存以加速后续查找
        this.buildDictMap(dictName)
        return this[dictName]
      } catch (error) {
        console.error(`Failed to load dict ${dictType}:`, error)
        return []
      }
    },
    async loadAllDicts() {
      const promises = Object.keys(dictTypeMap).map(key => this.loadDict(key))
      await Promise.all(promises)
    },
    /**
     * 为指定字典构建 Map 缓存，将 O(n) 查找降为 O(1)
     */
    buildDictMap(dictName) {
      const options = this[dictName]
      if (!options || options.length === 0) return
      this.dictMaps[dictName] = new Map(
        options.map(item => [String(item.value), item])
      )
    },
    getGenderOptions() {
      return this.genderOptions
    },
    getHealthStatusOptions() {
      return this.healthStatusOptions
    },
    getCheckInStatusOptions() {
      return this.checkInStatusOptions
    },
    getNursingLevelOptions() {
      return this.nursingLevelOptions
    },
    getFamilyRelationOptions() {
      return this.familyRelationOptions
    },
    getAuditStatusOptions() {
      return this.auditStatusOptions
    },
    getReservationStatusOptions() {
      return this.reservationStatusOptions
    },
    getReservationTypeOptions() {
      return this.reservationTypeOptions
    },
    getBedStatusOptions() {
      return this.bedStatusOptions
    },
    getRoomStatusOptions() {
      return this.roomStatusOptions
    },
    getPlanStatusOptions() {
      return this.planStatusOptions
    },
    getYesNoOptions() {
      return this.yesNoOptions
    },
    getRoomTypeOptions() {
      return this.roomTypeOptions
    },
    getDictOptions(dictName) {
      const dictMap = {
        gender: this.genderOptions,
        health_status: this.healthStatusOptions,
        check_in_status: this.checkInStatusOptions,
        nursing_level: this.nursingLevelOptions,
        family_relation: this.familyRelationOptions,
        audit_status: this.auditStatusOptions,
        reservation_status: this.reservationStatusOptions,
        reservation_type: this.reservationTypeOptions,
        bed_status: this.bedStatusOptions,
        room_status: this.roomStatusOptions,
        room_type: this.roomTypeOptions,
        plan_status: this.planStatusOptions,
        yes_no: this.yesNoOptions
      }
      return dictMap[dictName] || []
    },
    getDictLabel(dictName, value) {
      // 优先使用 Map 缓存，未命中时回退到数组查找
      const map = this.dictMaps[dictName]
      if (map) {
        const item = map.get(String(value))
        return item ? item.label : '未知'
      }
      const options = this.getDictOptions(dictName)
      const item = options.find(opt => String(opt.value) === String(value))
      return item ? item.label : '未知'
    },
    getDictTagType(dictName, value) {
      const map = this.dictMaps[dictName]
      if (map) {
        const item = map.get(String(value))
        return item ? (item.tagType || item.elTagType || 'info') : 'info'
      }
      const options = this.getDictOptions(dictName)
      const item = options.find(opt => String(opt.value) === String(value))
      return item ? (item.tagType || item.elTagType || 'info') : 'info'
    }
  }
})

export default useNursingStore