<template>
  <div class="tab-pane has-selection-list">
    <div class="selection-area">
      <p class="area-title">区域内待选人员 ({{ sortedPersonData.length }})</p>
      <el-table
        ref="awaitSelectTable"
        :data="sortedPersonData"
        height="100%"
        row-key="phone"
        :row-class-name="getPersonRowClass"
        @selection-change="handleSelectionChange"
      >
        <el-table-column type="selection" width="55" align="center" :selectable="isRowSelectable" reserve-selection></el-table-column>
        <el-table-column prop="person_name" label="姓名"></el-table-column>
        <el-table-column prop="dept_name" label="部门"></el-table-column>
        <el-table-column prop="position" label="职务"></el-table-column>
        <el-table-column prop="phone" label="电话"></el-table-column>
        <el-table-column prop="status" label="状态">
          <template slot-scope="scope">
            {{ scope.row.status === '1' ? '空闲' : '任务中' }}
          </template>
        </el-table-column>
        <el-table-column label="距离">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
      </el-table>
    </div>
    <div class="selection-area">
      <p class="area-title">已选人员 ({{ selectedPersons.length }})</p>
      <el-table :data="selectedPersons" height="100%">
        <el-table-column prop="person_name" label="姓名"></el-table-column>
        <el-table-column prop="dept_name" label="部门"></el-table-column>
        <el-table-column label="是否专家" width="100" align="center">
          <template slot-scope="scope">
            {{ scope.row.is_expert==1 ? '是' : '否' }}
          </template>
        </el-table-column>
        <el-table-column label="距离" width="100">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" align="center">
          <template slot-scope="scope">
            <el-tooltip effect="dark" placement="top">
              <div slot="content" v-html="getVitalsTooltipContent(scope.row)"></div>
              <button class="action-btn view-btn">生命体征</button>
            </el-tooltip>
            <button class="delete-btn" @click="removeSelectedPerson(scope.row)">删除</button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script>
export default {
  name: 'person-dispatch-panel',
  props: {
    filterPersonData: { type: Array, default: () => [] },
    activeCaseData: { type: Object, default: null },
    selectedConfiguration: { type: Object, default: null },
    selectedPersons: { type: Array, default: () => [] }
  },
  watch: {
    sortedPersonData: {
      handler() {
        this.restoreSelection();
      },
      immediate: true,
    },
    selectedPersons: {
      handler() {
        this.restoreSelection();
      }
    }
  },
  data() {
    return {};
  },
  computed: {
    sortedPersonData() {
      if (!this.filterPersonData) return [];
      return [...this.filterPersonData].sort((a, b) => {
        const distA = parseFloat(this.calculateDistance(a));
        const distB = parseFloat(this.calculateDistance(b));
        if (isNaN(distA)) return 1;
        if (isNaN(distB)) return -1;
        return distA - distB;
      });
    }
  },
  methods: {
    restoreSelection() {
      this.$nextTick(() => {
        if (this.$refs.awaitSelectTable && this.sortedPersonData) {
          // Create a set of selected phones for faster lookup and to prevent issues with changing props
          const selectedPhones = new Set(this.selectedPersons.map(p => p.phone));

          this.sortedPersonData.forEach(row => {
            const isSelected = selectedPhones.has(row.phone);
            this.$refs.awaitSelectTable.toggleRowSelection(row, isSelected);
          });
        }
      });
    },
    calculateDistance(person) {
      if (!this.activeCaseData || !person.lng || !person.lat) {
        return '--';
      }
      const R = 6371;
      const lat1 = Number(this.activeCaseData.lat);
      const lon1 = Number(this.activeCaseData.lng);
      const lat2 = Number(person.lat);
      const lon2 = Number(person.lng);
      const dLat = (lat2 - lat1) * Math.PI / 180;
      const dLon = (lon2 - lon1) * Math.PI / 180;
      const a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2) +
        Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
        Math.sin(dLon / 2) * Math.sin(dLon / 2);
      const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
      const distance = R * c;
      return `${distance.toFixed(2)} Km`;
    },
    handleSelectionChange(selection) {
      this.selectedPersons = selection;
      this.$emit('selection-change', selection);
    },
    removeSelectedPerson(person) {
      this.$refs.awaitSelectTable.toggleRowSelection(person, false);
    },
    getPersonRowClass({ row, rowIndex }) {
      if (row.status !== '1') {
        return 'row-disabled';
      }
      if (this.selectedConfiguration && this.selectedConfiguration.dept_codes) {
        const recommendedDepts = this.selectedConfiguration.dept_codes.split(',');
        if (recommendedDepts.includes(row.dept_code)) {
          return 'row-recommended';
        }
      }
      return '';
    },
    isRowSelectable(row, index) {
      return row.status === '1';
    },
    getVitalsTooltipContent(person) {
      return `
        电量: ${person.battery != null ? person.battery + '%' : '--'}<br>
        心率: ${person.heart_rate || '--'}<br>
        血氧: ${person.blood_oxygen || '--'}<br>
        睡眠: ${person.sleep_score || '--'}<br>
        步数: ${person.step_count || '--'}
      `;
    }
  }
}
</script>

<style scoped>
.tab-pane {
  padding: 15px;
  display: flex;
  flex-direction: column;
  height: 100%;
}

/* Element UI Table Styles Override */
.tab-pane >>> .el-table {
  background-color: transparent;
  color: #ccc;
}
.tab-pane >>> .el-table th, .tab-pane >>> .el-table tr {
  background-color: transparent;
}
.tab-pane >>> .el-table td, .tab-pane >>> .el-table th.is-leaf {
  border-bottom: 1px solid rgba(0, 188, 255, 0.2);
}
.tab-pane >>> .el-table--enable-row-hover .el-table__body tr:hover>td {
  background-color: rgba(0, 188, 255, 0.1);
}
.tab-pane >>> .el-table .el-table__header-wrapper th {
    background: rgba(0, 188, 255, 0.1);
}
.tab-pane >>> .el-table::before { /* Remove the bottom border of the table */
  height: 0;
}
.tab-pane >>> .el-table .row-disabled {
    background-color: rgba(255, 73, 73, 0.2) !important;
}
.tab-pane >>> .el-table .row-recommended {
    background-color: rgba(0, 255, 128, 0.2) !important;
}
.tab-pane.has-selection-list {
  padding: 0;
}
.selection-area {
  padding: 15px;
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.selection-area:first-child {
  border-bottom: 1px solid #00bcff;
}
.area-title {
  margin: 0 0 10px 0;
  font-size: 16px;
  height: 20px;
    line-height: 20px;
  color: #00bcff;
}
.table-container {
  flex-grow: 1;
  overflow-y: auto;
}
.delete-btn {
  background: transparent;
  border: 1px solid #ff4949;
  color: #ff4949;
  padding: 2px 6px;
  border-radius: 3px;
  cursor: pointer;
}
.delete-btn:hover {
  background: rgba(255, 73, 73, 0.2);
}
.action-btn.view-btn {
  background: transparent;
  border: 1px solid #00bcff;
  color: #00bcff;
  padding: 2px 6px;
  border-radius: 3px;
  cursor: pointer;
  margin-right: 15px;
}
.action-btn.view-btn:hover {
    background: rgba(0, 188, 255, 0.1);
}
.details-table {
    width: 100%;
    border-collapse: collapse;
    text-align: center;
    font-size: 14px;
}
.details-table th, .details-table td {
    border: 1px solid rgba(0, 188, 255, 0.2);
    padding: 8px;
}
.details-table th {
    background: rgba(0, 188, 255, 0.1);
    font-weight: normal;
}
</style>
