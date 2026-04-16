<template>
  <div class="tab-pane has-selection-list">
    <div class="selection-area">
      <div class="area-header">
        <p class="area-title">区域内待选车辆 ({{ sortedVehicleData.length }})</p>
        <el-input
          v-model="searchQuery"
          placeholder="按车辆名称搜索"
          clearable
          size="mini"
          class="search-input"
        ></el-input>
      </div>
      <el-table
        ref="awaitSelectTable"
        :data="sortedVehicleData"
        height="100%"
        row-key="vehicle_code"
        :row-class-name="getVehicleRowClass"
        @selection-change="handleSelectionChange"
      >
        <el-table-column type="selection" width="55" align="center" reserve-selection></el-table-column>
        <el-table-column prop="vehicle_name" label="车辆名称"></el-table-column>
        <el-table-column prop="plate_number" label="车牌号"></el-table-column>
        <el-table-column prop="belong_dept" label="所属部门"></el-table-column>
        <el-table-column prop="driver_name" label="驾驶员"></el-table-column>
        <el-table-column prop="driver_phone" label="电话"></el-table-column>
        <el-table-column prop="dict_name" label="车辆类型"></el-table-column>
        <el-table-column label="距离">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
      </el-table>
    </div>
    <div class="selection-area">
      <p class="area-title">已选车辆 ({{ selectedVehicles.length }})</p>
      <el-table :data="selectedVehicles" height="100%">
        <el-table-column prop="vehicle_name" label="车辆名称"></el-table-column>
        <el-table-column prop="plate_number" label="车牌号"></el-table-column>
        <el-table-column prop="driver_name" label="驾驶员"></el-table-column>
        <el-table-column label="距离" width="100">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center">
          <template slot-scope="scope">
            <button class="delete-btn" @click="removeSelectedVehicle(scope.row)">删除</button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script>
export default {
  name: 'VehicleDispatchPanel',
  props: {
    filterVehicleData: {
      type: Array,
      default: () => []
    },
    activeCaseData: {
      type: Object,
      default: null
    },
    selectedVehicles: {
        type: Array,
        default: () => []
    },
    selectedConfiguration: {
        type: Object,
        default: null
    }
  },
  data() {
    return {
      searchQuery: ''
    };
  },
  watch: {
    sortedVehicleData: {
      handler() {
        this.restoreSelection();
      },
      immediate: true,
    },
    selectedVehicles: {
      handler() {
        this.restoreSelection();
      }
    }
  },
  computed: {
    sortedVehicleData() {
        if (!this.filterVehicleData) return [];
        let dataToProcess = [...this.filterVehicleData];
        if (this.searchQuery) {
            dataToProcess = dataToProcess.filter(vehicle =>
                vehicle.vehicle_name.toLowerCase().includes(this.searchQuery.toLowerCase())
            );
        }
        return dataToProcess.sort((a, b) => {
            const distA = parseFloat(this.calculateDistance(a));
            const distB = parseFloat(this.calculateDistance(b));
            if (isNaN(distA)) return 1;
            if (isNaN(distB)) return -1;
            return distA - distB;
        });
    }
  },
  methods: {
    getVehicleRowClass({ row }) {
      if (this.selectedConfiguration && this.selectedConfiguration.things_type_names) {
        const recommendedTypes = this.selectedConfiguration.things_type_names.split(',');
        if (row.dict_name && recommendedTypes.includes(row.dict_name)) {
          return 'row-recommended';
        }
      }
      return '';
    },
    restoreSelection() {
      this.$nextTick(() => {
        if (this.$refs.awaitSelectTable && this.sortedVehicleData) {
          const selectedIds = new Set(this.selectedVehicles.map(v => v.vehicle_code));
          this.sortedVehicleData.forEach(row => {
            const isSelected = selectedIds.has(row.vehicle_code);
            this.$refs.awaitSelectTable.toggleRowSelection(row, isSelected);
          });
        }
      });
    },
    calculateDistance(vehicle) {
      if (!this.activeCaseData || !vehicle.lng || !vehicle.lat) {
        return '--';
      }
      const R = 6371; // Radius of the Earth in km
      const lat1 = Number(this.activeCaseData.lat);
      const lon1 = Number(this.activeCaseData.lng);
      const lat2 = Number(vehicle.lat);
      const lon2 = Number(vehicle.lng);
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
      this.$emit('selection-change', selection);
    },
    removeSelectedVehicle(vehicle) {
      this.$refs.awaitSelectTable.toggleRowSelection(vehicle, false);
    }
  }
}
</script>

<style scoped>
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
.area-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 10px;
}
.area-title {
    margin: 0;
    font-size: 16px;
    height: 20px;
    line-height: 20px;
    color: #00bcff;
}
.search-input {
    width: 200px;
}

.search-input >>> .el-input__inner {
    background: rgba(0, 188, 255, 0.1);
    border: 1px solid #00bcff;
    color: #fff;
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
.tab-pane >>> .el-table::before {
  height: 0;
}
.tab-pane >>> .el-table .row-recommended {
    background-color: rgba(0, 255, 128, 0.2) !important;
}
</style>
