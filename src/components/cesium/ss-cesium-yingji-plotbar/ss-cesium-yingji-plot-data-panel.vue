<template>
  <div class="sidebar-panel layout-layer">
    <div class="sidebar-header">
      <h3>{{ sidebarTitle }}</h3>
      <span class="close-btn" @click="closePanel">×</span>
    </div>
    <div class="plan-selector-container">
      <span class="plan-label">当前应急预案:</span>
      <el-select v-model="selectedConfigId" placeholder="请选择预案" size="mini">
        <el-option
          v-for="config in configurations"
          :key="config.id"
          :label="config.config_name"
          :value="config.id">
        </el-option>
      </el-select>
      <button v-if="selectedConfiguration" @click="showPlanDetails" class="action-btn view-btn">查看建议</button>
    </div>
    <div class="sidebar-content">
      <div class="tab-bar">
        <button :class="{ active: activeTab === 'person' }" @click="setActiveTab('person')">人员 ({{ filterPersonData.length }})</button>
        <button :class="{ active: activeTab === 'hub' }" @click="setActiveTab('hub')">仓库物资 ({{ filterThingsData.length }})</button>
        <button :class="{ active: activeTab === 'vehicle' }" @click="setActiveTab('vehicle')">车辆 ({{ filterVehicleData.length }})</button>
        <!-- <button :class="{ active: activeTab === 'team' }" @click="setActiveTab('team')">队伍 ({{ filterTeamData.length }})</button> -->
      </div>
      <div class="tab-content">
        <person-dispatch-panel
          v-if="activeTab === 'person'"
          :filter-person-data="filterPersonData"
          :active-case-data="activeCaseData"
          :selected-configuration="selectedConfiguration"
          :selected-persons="selectedPersons"
          @selection-change="handlePersonSelectionChange"
        ></person-dispatch-panel>
        <hub-dispatch-panel
          v-if="activeTab === 'hub'"
          :filter-things-data="filterThingsData"
          :active-case-data="activeCaseData"
          :selected-things="selectedThings"
          @selection-change="handleThingsSelectionChange"
          :selected-configuration="selectedConfiguration"
          :dict="dict"
        ></hub-dispatch-panel>
        <vehicle-dispatch-panel
          v-if="activeTab === 'vehicle'"
          :filter-vehicle-data="filterVehicleData"
          :active-case-data="activeCaseData"
          :selected-vehicles="selectedVehicles"
          @selection-change="handleVehicleSelectionChange"
          :selected-configuration="selectedConfiguration"
        ></vehicle-dispatch-panel>
        <div v-if="activeTab === 'team'" class="tab-pane">
          <!-- 队伍业务操作区域 -->
          <p>队伍列表和操作</p>
        </div>
      </div>
    <div class="sidebar-footer">
      <el-button @click="autoMatchAndSelect" class="action-btn">一键匹配</el-button>
      <el-button
        class="action-btn sim-btn"
        :disabled="!canStartSimulation"
        @click="emitStartSimulation"
      >模拟推演</el-button>
      <el-button type="warnning" class="dispatch-btn" @click="isDispatchTaskPanelVisible = true">立即处置</el-button>
    </div>
  </div>
  <dispatch-task-panel
    :show="isDispatchTaskPanelVisible"
    :sidebar-title="sidebarTitle"
    :selected-persons="selectedPersons"
    :selected-things="selectedThings"
    :selected-vehicles="selectedVehicles"
        :active-case-data="activeCaseData"
    :dict="dict"
    @close="isDispatchTaskPanelVisible = false"
    @close-all="handleCloseAll"
  ></dispatch-task-panel>
  </div>
</template>

<script>
import PersonDispatchPanel from './components/person-dispatch-panel.vue';
import HubDispatchPanel from './components/hub-dispatch-panel.vue';
import VehicleDispatchPanel from './components/vehicle-dispatch-panel.vue';
import DispatchTaskPanel from './components/dispatch-task-panel.vue';

export default {
  name: 'ss-cesium-yingji-plot-data-panel',
  components: {
    PersonDispatchPanel,
    HubDispatchPanel,
    VehicleDispatchPanel,
    DispatchTaskPanel
  },
  props: {
    filterCaseData: { type: Array, default: () => [] },
    filterPersonData: { type: Array, default: () => [] },
    filterVehicleData: { type: Array, default: () => [] },
    filterHubData: { type: Array, default: () => [] },
    filterTeamData: { type: Array, default: () => [] },
    filterThingsData: { type: Array, default: () => [] },
    dict: { type: Object, default: () => ({}) },
    activeCaseData: { type: Object, default: null }
  },
  data() {
    return {
      activeTab: 'person', // 默认激活第一个tab
      selectedPersons: [],
      selectedThings: [],
      selectedVehicles: [],
      configurations: [], // 存储应急预案列表
      selectedConfigId: null, // 选中的应急预案ID
      isDispatchTaskPanelVisible: false
    };
  },
  computed: {
    sidebarTitle() {
      if (!this.activeCaseData) {
        return '事件处置';
      }
      const reporter = this.activeCaseData.reporter_name || '匿名';
      const caseType = (this.dict.case_type && this.dict.case_type[this.activeCaseData.case_type]) || '未知类型';
      return `${reporter}上报${caseType}事件的处置`;
    },
    selectedConfiguration() {
      if (!this.selectedConfigId || !this.configurations.length) {
        return null;
      }
      return this.configurations.find(c => c.id === this.selectedConfigId);
    },
    canStartSimulation() {
      if (!this.activeCaseData) return false;
      const n =
        (this.selectedPersons && this.selectedPersons.length) +
        (this.selectedThings && this.selectedThings.length) +
        (this.selectedVehicles && this.selectedVehicles.length);
      return n > 0;
    }
  },
  watch: {
    activeCaseData: {
      handler(newCase) {
        if (newCase && this.configurations.length > 0) {
          this.setDefaultConfiguration(newCase);
        }
      },
      immediate: true
    },
    configurations(newConfigs) {
      if (newConfigs.length > 0 && this.activeCaseData) {
        this.setDefaultConfiguration(this.activeCaseData);
      }
    },
    selectedPersons: {
      deep: true,
      handler() {
        this.emitDispatchSelection();
      }
    },
    selectedThings: {
      deep: true,
      handler() {
        this.emitDispatchSelection();
      }
    },
    selectedVehicles: {
      deep: true,
      handler() {
        this.emitDispatchSelection();
      }
    }
  },
  mounted() {
    this.fetchConfigurations();
    this.$nextTick(() => this.emitDispatchSelection());
  },
  methods: {
      async fetchConfigurations() {
        try {
          const response = await fetch('/ss-data-api/QPROXY?__name__=yingji_get_configuration');
          const res = await response.json();
          if (res.err === 0) {
            this.configurations = res.data;
          } else {
            console.error('Failed to fetch configurations:', res.msg);
            this.configurations = [];
          }
        } catch (error) {
          console.error('Error fetching configurations:', error);
          this.configurations = [];
        }
      },
      setDefaultConfiguration(caseData) {
        const defaultConfig = this.configurations.find(c => c.adapted_case === caseData.case_type);
        if (defaultConfig) {
          this.selectedConfigId = defaultConfig.id;
        } else {
          this.selectedConfigId = null;
        }
      },
      showPlanDetails() {
        if (this.selectedConfiguration) {
          const config = this.selectedConfiguration;
          const suggestions = config.emergency_suggestion.split('；').map((s, index) => `<li>${s}</li>`).join('');
          const content = `
            <div class="plan-details-content">
              <div class="plan-details-row">
                <strong class="plan-details-label">处置部门:</strong>
                <span>${config.dept_names || '--'}</span>
              </div>
              <div class="plan-details-row">
                <strong class="plan-details-label">车辆及物资类型:</strong>
                <span>${config.things_type_names || '--'}</span>
              </div>
              <strong class="plan-details-label">应急建议:</strong>
              <ul class="suggestion-list">${suggestions}</ul>
            </div>
          `;
          this.$alert(content, config.config_name, {
            dangerouslyUseHTMLString: true,
            customClass: 'plan-details-dialog'
          });
        }
      },
      emitDispatchSelection() {
        this.$emit('dispatch-selection-change', {
          selectedPersons: [...(this.selectedPersons || [])],
          selectedThings: [...(this.selectedThings || [])],
          selectedVehicles: [...(this.selectedVehicles || [])]
        });
      },
      handlePersonSelectionChange(selection) {
        this.selectedPersons = selection;
      },
      handleThingsSelectionChange(selection) {
        this.selectedThings = selection;
      },
      handleVehicleSelectionChange(selection) {
        this.selectedVehicles = selection;
      },
      setActiveTab(tabName) {
        this.activeTab = tabName;
      },
      closePanel() {
        this.$emit('close');
      },
      emitStartSimulation() {
        if (!this.canStartSimulation) {
          this.$message.warning('请先勾选人员、物资或车辆');
          return;
        }
        this.isDispatchTaskPanelVisible = false;
        this.$emit('start-simulation', {
          selectedPersons: [...(this.selectedPersons || [])],
          selectedThings: [...(this.selectedThings || [])],
          selectedVehicles: [...(this.selectedVehicles || [])],
          activeCaseData: this.activeCaseData
        });
      },
      async autoMatchAndSelect() {
        const performMatching = () => {
          if (!this.selectedConfiguration) {
            this.$message.warning('请先选择一个应急预案');
            return;
          }
      
          const config = this.selectedConfiguration;
      
          // --- Person Matching ---
          if (config.dept_codes) {
            const recommendedDepts = config.dept_codes.split(',');
            const sortedPersons = [...this.filterPersonData].sort((a, b) => {
              const distA = this.calculateDistance(a.lng, a.lat);
              const distB = this.calculateDistance(b.lng, b.lat);
              if (isNaN(distA)) return 1;
              if (isNaN(distB)) return -1;
              return distA - distB;
            });
            const firstMatchedPerson = sortedPersons.find(p =>
              p.status === '1' && recommendedDepts.includes(p.dept_code)
            );
            this.selectedPersons = firstMatchedPerson ? [firstMatchedPerson] : [];
          } else {
            this.selectedPersons = [];
          }
      
          // --- Thing Matching ---
          if (config.things_type_names && this.dict.things_type) {
            const recommendedTypes = config.things_type_names.split(',');
            const sortedThings = [...this.filterThingsData].sort((a, b) => {
              const distA = this.calculateDistance(a.lng, a.lat);
              const distB = this.calculateDistance(b.lng, b.lat);
              if (isNaN(distA)) return 1;
              if (isNaN(distB)) return -1;
              return distA - distB;
            });
            const firstMatchedThing = sortedThings.find(t => {
              const thingTypeName = this.dict.things_type[t.things_type];
              return thingTypeName && recommendedTypes.includes(thingTypeName);
            });
            this.selectedThings = firstMatchedThing ? [firstMatchedThing] : [];
          } else {
            this.selectedThings = [];
          }
      
          // --- Vehicle Matching ---
          if (config.things_type_names) {
            const recommendedTypes = config.things_type_names.split(',');
            const sortedVehicles = [...this.filterVehicleData].sort((a, b) => {
              const distA = this.calculateDistance(a.lng, a.lat);
              const distB = this.calculateDistance(b.lng, b.lat);
              if (isNaN(distA)) return 1;
              if (isNaN(distB)) return -1;
              return distA - distB;
            });
            const firstMatchedVehicle = sortedVehicles.find(v =>
              v.dict_name && recommendedTypes.includes(v.dict_name)
            );
            this.selectedVehicles = firstMatchedVehicle ? [firstMatchedVehicle] : [];
          } else {
            this.selectedVehicles = [];
          }
      
          if (this.selectedPersons.length === 0 && this.selectedThings.length === 0 && this.selectedVehicles.length === 0) {
            this.$message.info('根据当前预案，在区域内未匹配到可调度的资源。');
            return;
          }
      
          this.$message.success('已为您选择当前方案的最佳匹配项');
          this.isDispatchTaskPanelVisible = true;
        };
      
        if (this.selectedPersons.length > 0 || this.selectedThings.length > 0 || this.selectedVehicles.length > 0) {
          try {
            await this.$confirm('一键匹配将覆盖已选项，是否确认？', '提示', {
              confirmButtonText: '确定',
              cancelButtonText: '取消',
              type: 'warning'
            });
            performMatching();
          } catch (error) {
            this.$message.info('已取消操作');
          }
        } else {
          performMatching();
        }
      },
      calculateDistance(lng, lat) {
          if (!this.activeCaseData || !lng || !lat) {
          return NaN;
          }
          const R = 6371;
          const lat1 = Number(this.activeCaseData.lat);
          const lon1 = Number(this.activeCaseData.lng);
          const lat2 = Number(lat);
          const lon2 = Number(lng);
          const dLat = (lat2 - lat1) * Math.PI / 180;
          const dLon = (lon2 - lon1) * Math.PI / 180;
          const a =
          Math.sin(dLat / 2) * Math.sin(dLat / 2) +
          Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
          Math.sin(dLon / 2) * Math.sin(dLon / 2);
          const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
          return R * c;
      },
      handleCloseAll() {
        this.isDispatchTaskPanelVisible = false;
        this.$emit('exit-dispatch');
      }
    }
  }
</script>

<style scoped>
.layout-layer {
  pointer-events: all;
}
.sidebar-panel {
  position: fixed;
  top: 70px;
  right: 20px;
  width: 700px; /* 再次拉宽 */
  height: calc(100% - 100px); /* 进一步缩小高度 */
  background: rgba(13, 33, 62, 0.95);
  border: 1px solid #00bcff;
  color: white;
  z-index: 999999;
  display: flex;
  flex-direction: column;
  box-shadow: -5px 0 25px rgba(0, 188, 255, 0.2);
  border-radius: 4px;
}
.sidebar-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 15px;
  background: rgba(0, 188, 255, 0.2);
  flex-shrink: 0;
}
.sidebar-header h3 {
  margin: 0;
  font-size: 18px;
}
.sidebar-header .close-btn {
  cursor: pointer;
  font-size: 24px;
}
.sidebar-content {
  flex-grow: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.tab-bar {
  display: flex;
  flex-shrink: 0;
  border-bottom: 1px solid #00bcff;
}
.tab-bar button {
  flex: 1;
  padding: 10px;
  background: transparent;
  border: none;
  color: #ccc;
  cursor: pointer;
  font-size: 14px;
  border-bottom: 2px solid transparent;
  transition: all 0.3s;
  cursor: pointer;
}
.tab-bar button:hover {
  color: #fff;
  background: rgba(0, 188, 255, 0.1);
}
.tab-bar button.active {
  color: #00bcff;
  border-bottom-color: #00bcff;
}
.tab-content {
  flex-grow: 1;
  overflow-y: auto;
}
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
.plan-selector-container {
  padding: 10px 15px;
  display: flex;
  align-items: center;
  border-bottom: 1px solid #00bcff;
}

.plan-label {
  margin-right: 10px;
  font-size: 14px;
  color: #00bcff;
}

.plan-selector-container .el-select {
  flex-grow: 1;
  margin-right: 10px;
}

.layout-layer >>> .el-select .el-input__inner {
    background: rgba(0, 188, 255, 0.1);
    border: 1px solid #00bcff;
    color: #fff;
}
.layout-layer >>> .el-select .el-input__inner::placeholder {
    color: #ccc;
}
.layout-layer >>> .el-popper .el-select-dropdown {
    background: rgba(13, 33, 62, 0.95);
    border: 1px solid #00bcff;
}
.layout-layer >>> .el-popper .el-select-dropdown__item {
    color: #ccc;
}
.layout-layer >>> .el-popper .el-select-dropdown__item.hover,
.layout-layer >>> .el-popper .el-select-dropdown__item:hover {
    background-color: rgba(0, 188, 255, 0.1);
}
.layout-layer >>> .el-popper[x-placement^="bottom"] .popper__arrow::after {
    border-bottom-color: #00bcff;
}
.layout-layer >>> .plan-details-dialog {
    width: 600px;
    background: rgba(13, 33, 62, 0.95);
    border: 1px solid #00bcff;
}
.layout-layer >>> .plan-details-dialog .el-message-box__header {
    background: rgba(0, 188, 255, 0.2);
    color: #fff;
    border-bottom: 1px solid #00bcff;
}
.layout-layer >>> .plan-details-dialog .el-message-box__title {
    color: #fff;
}
.layout-layer >>> .plan-details-dialog .el-message-box__content {
    max-height: 400px;
    overflow-y: auto;
    color: #ccc;
    font-size: 14px;
}
.layout-layer >>> .plan-details-dialog .plan-details-content {
    text-align: left;
}
.layout-layer >>> .plan-details-dialog .plan-details-row {
    margin-bottom: 10px;
}
.layout-layer >>> .plan-details-dialog .plan-details-label {
    color: #00bcff;
    margin-right: 8px;
    font-weight: normal;
}
.layout-layer >>> .plan-details-dialog .suggestion-list {
    padding-left: 20px;
    margin-top: 5px;
    list-style: decimal;
}
.layout-layer >>> .plan-details-dialog .suggestion-list li {
    margin-bottom: 5px;
}
.layout-layer >>> .plan-details-dialog .el-message-box__btns .el-button--primary {
    background-color: #00bcff;
    border-color: #00bcff;
}
.dispatch-btn{
  margin-top:-10px;
}
</style>
