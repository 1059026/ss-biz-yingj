<template>
  <div class="tab-pane has-selection-list">
    <div class="selection-area">
        <div class="area-header">
            <p class="area-title">区域内待选物资 ({{ sortedThingsData.length }})</p>
            <el-input
                v-model="searchQuery"
                placeholder="按物资名称搜索"
                clearable
                size="mini"
                class="search-input"
            ></el-input>
        </div>
      <el-table
        ref="awaitSelectTable"
        :data="sortedThingsData"
        height="100%"
        row-key="things_id"
        :row-class-name="getThingRowClass"
        @selection-change="handleSelectionChange"
      >
        <el-table-column type="selection" width="55" align="center" reserve-selection></el-table-column>
        <el-table-column prop="things_name" label="物资名称"></el-table-column>
        <el-table-column prop="things_num" label="当前数量"></el-table-column>
        <el-table-column prop="max_num" label="最大容量"></el-table-column>
        <el-table-column prop="hub_name" label="仓库名称"></el-table-column>
        <el-table-column label="距离">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
      </el-table>
    </div>
    <div class="selection-area">
      <p class="area-title">已选物资 ({{ selectedThings.length }})</p>
      <el-table :data="selectedThings" height="100%">
        <el-table-column prop="things_name" label="物资名称"></el-table-column>
        <el-table-column prop="hub_name" label="仓库名称"></el-table-column>
        <el-table-column prop="things_num" label="当前数量"></el-table-column>
        <el-table-column label="距离" width="100">
          <template slot-scope="scope">
            {{ calculateDistance(scope.row) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center">
          <template slot-scope="scope">
            <button class="delete-btn" @click="removeSelectedThing(scope.row)">删除</button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script>
export default {
  name: 'HubDispatchPanel',
  props: {
    filterThingsData: {
      type: Array,
      default: () => []
    },
    activeCaseData: {
      type: Object,
      default: null
    },
    selectedThings: {
        type: Array,
        default: () => []
    },
    selectedConfiguration: {
        type: Object,
        default: null
    },
    dict: {
        type: Object,
        default: () => ({})
    }
  },
  data() {
    return {
      searchQuery: ''
    };
  },
  watch: {
    sortedThingsData: {
      handler() {
        this.restoreSelection();
      },
      immediate: true,
    },
    selectedThings: {
      handler() {
        this.restoreSelection();
      }
    }
  },
  computed: {
    sortedThingsData() {
        if (!this.filterThingsData) return [];
        let dataToProcess = [...this.filterThingsData];
        if (this.searchQuery) {
            dataToProcess = dataToProcess.filter(thing =>
                thing.things_name.toLowerCase().includes(this.searchQuery.toLowerCase())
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
    getThingRowClass({ row }) {
      if (this.selectedConfiguration && this.selectedConfiguration.things_type_names && this.dict.things_type) {
        const recommendedTypes = this.selectedConfiguration.things_type_names.split(',');
        const thingTypeName = this.dict.things_type[row.things_type];
        if (thingTypeName && recommendedTypes.includes(thingTypeName)) {
          return 'row-recommended';
        }
      }
      return '';
    },
    restoreSelection() {
      this.$nextTick(() => {
        if (this.$refs.awaitSelectTable && this.sortedThingsData) {
          const selectedIds = new Set(this.selectedThings.map(t => t.things_id));
          this.sortedThingsData.forEach(row => {
            const isSelected = selectedIds.has(row.things_id);
            this.$refs.awaitSelectTable.toggleRowSelection(row, isSelected);
          });
        }
      });
    },
    calculateDistance(thing) {
      if (!this.activeCaseData || !thing.lng || !thing.lat) {
        return '--';
      }
      const R = 6371; // Radius of the Earth in km
      const lat1 = Number(this.activeCaseData.lat);
      const lon1 = Number(this.activeCaseData.lng);
      const lat2 = Number(thing.lat);
      const lon2 = Number(thing.lng);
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
    removeSelectedThing(thing) {
      this.$refs.awaitSelectTable.toggleRowSelection(thing, false);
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
