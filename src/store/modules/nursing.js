import { defineStore } from 'pinia'

const useNursingStore = defineStore('nursing', {
  state: () => ({
    genderOptions: [
      { label: '男', value: 0, tagType: '' },
      { label: '女', value: 1, tagType: 'danger' }
    ],
    healthStatusOptions: [
      { label: '健康', value: 0, tagType: 'success' },
      { label: '良好', value: 1, tagType: 'primary' },
      { label: '较差', value: 2, tagType: 'warning' },
      { label: '重病', value: 3, tagType: 'danger' }
    ],
    checkInStatusOptions: [
      { label: '未入住', value: 0, tagType: 'info' },
      { label: '已入住', value: 1, tagType: 'success' },
      { label: '退住中', value: 2, tagType: 'warning' },
      { label: '已退住', value: 3, tagType: 'danger' }
    ],
    nursingLevelOptions: [
      { label: '自理', value: 1, tagType: 'success' },
      { label: '半自理', value: 2, tagType: 'primary' },
      { label: '全护理', value: 3, tagType: 'warning' },
      { label: '特护', value: 4, tagType: 'danger' }
    ],
    familyRelationOptions: [
      { label: '子女', value: '子女', tagType: '' },
      { label: '配偶', value: '配偶', tagType: '' },
      { label: '父母', value: '父母', tagType: '' },
      { label: '兄弟姐妹', value: '兄弟姐妹', tagType: '' },
      { label: '其他', value: '其他', tagType: 'info' }
    ],
    auditStatusOptions: [
      { label: '待审核', value: 0, tagType: 'warning' },
      { label: '审核通过', value: 1, tagType: 'success' },
      { label: '审核拒绝', value: 2, tagType: 'danger' }
    ],
    reservationStatusOptions: [
      { label: '待确认', value: 0, tagType: 'warning' },
      { label: '已确认', value: 1, tagType: 'success' },
      { label: '已取消', value: 2, tagType: 'info' },
      { label: '已完成', value: 3, tagType: 'success' }
    ],
    reservationTypeOptions: [
      { label: '参观预约', value: 0, tagType: 'primary' },
      { label: '探访预约', value: 1, tagType: 'success' }
    ],
    bedStatusOptions: [
      { label: '空床', value: 0, tagType: 'success' },
      { label: '已入住', value: 1, tagType: 'danger' },
      { label: '维修中', value: 2, tagType: 'warning' },
      { label: '预订', value: 3, tagType: 'info' }
    ],
    roomStatusOptions: [
      { label: '空闲', value: 0, tagType: 'success' },
      { label: '部分入住', value: 1, tagType: 'primary' },
      { label: '满员', value: 2, tagType: 'danger' }
    ],
    roomTypeOptions: [
      { label: '单人间', value: '0', tagType: 'success' },
      { label: '双人间', value: '1', tagType: 'primary' },
      { label: '三人间', value: '2', tagType: '' },
      { label: '四人间', value: '3', tagType: '' },
      { label: '套间', value: '4', tagType: 'warning' },
      { label: 'VIP间', value: '5', tagType: 'danger' }
    ],
    planStatusOptions: [
      { label: '启用', value: 0, tagType: 'success' },
      { label: '停用', value: 1, tagType: 'info' }
    ],
    yesNoOptions: [
      { label: '否', value: 0, tagType: 'info' },
      { label: '是', value: 1, tagType: 'success' }
    ]
  }),
  actions: {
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
      const item = options.find(opt => opt.value === value)
      return item ? item.label : '未知'
    },
    getDictTagType(dictName, value) {
      const options = this.getDictOptions(dictName)
      const item = options.find(opt => opt.value === value)
      return item ? item.tagType : 'info'
    }
  }
})

export default useNursingStore
