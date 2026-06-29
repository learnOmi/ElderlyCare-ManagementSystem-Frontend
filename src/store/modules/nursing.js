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
    yesNoOptions: []
  }),
  actions: {
    async loadDict(dictName) {
      const dictType = dictTypeMap[dictName]
      if (!dictType) return []
      if (this[dictName] && this[dictName].length > 0) {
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
      const options = this.getDictOptions(dictName)
      const item = options.find(opt => String(opt.value) === String(value))
      return item ? item.label : '未知'
    },
    getDictTagType(dictName, value) {
      const options = this.getDictOptions(dictName)
      const item = options.find(opt => String(opt.value) === String(value))
      return item ? (item.tagType || item.elTagType || 'info') : 'info'
    }
  }
})

export default useNursingStore