<template>
  <div class="dispatch-task-panel" v-if="show">
    <div class="panel-header">
      <h3>{{ title }}</h3>
      <span class="close-btn" @click="closePanel">×</span>
    </div>
    <div class="panel-content">
      <el-divider content-position="left">处置流程</el-divider>
      <div v-if="isLoadingWorkflow" class="workflow-loading">加载中...</div>
      <div v-else class="workflow-container">
        <el-steps :active="activeStep" finish-status="success" align-center>
          <el-step v-for="node in workflowNodes" :key="node.id" :title="node.text.value" :status="node.status"></el-step>
        </el-steps>
      </div>

      <el-divider content-position="left">事件详情</el-divider>
      <el-alert
        v-if="activeCaseData"
        title="事件详情"
        type="info"
        :description="caseDescription"
        :closable="false"
      ></el-alert>
      <el-divider content-position="left">调度资源</el-divider>
      <el-alert
        title="参与人员"
        type="info"
        :description="personDescription"
        :closable="false"
        v-if="selectedPersons.length"
      ></el-alert>
      <el-alert
        title="携带物资"
        type="info"
        :description="thingDescription"
        :closable="false"
        v-if="selectedThings.length"
      ></el-alert>
      <el-alert
        title="调度车辆"
        type="info"
        :description="vehicleDescription"
        :closable="false"
        v-if="selectedVehicles.length"
      ></el-alert>
      <el-alert
        title="没有选择任何资源"
        type="warning"
        description="请返回选择需要调度的人员、物资或车辆。"
        :closable="false"
        v-if="!selectedPersons.length && !selectedThings.length && !selectedVehicles.length"
      ></el-alert>
    </div>
    <div class="panel-footer">
      <el-button type="primary" @click="sendDispatchCommand">指令下发</el-button>
      <el-button type="warning" @click="startGroupMeeting">一键组会</el-button>
    </div>
    <group-meeting-dialog
      :visible.sync="groupMeetingDialogVisible"
      :initial-participants="selectedPersons"
      @close="groupMeetingDialogVisible = false"
    />
  </div>
</template>

<script>
import GroupMeetingDialog from './group-meeting-dialog.vue';
import axios from 'axios';

export default {
  name: 'DispatchTaskPanel',
  components: {
    GroupMeetingDialog
  },
  props: {
    show: {
      type: Boolean,
      default: false
    },
    sidebarTitle: {
      type: String,
      default: ''
    },
    selectedPersons: {
      type: Array,
      default: () => []
    },
    selectedThings: {
      type: Array,
      default: () => []
    },
    selectedVehicles: {
      type: Array,
      default: () => []
    },
    activeCaseData: {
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
      groupMeetingDialogVisible: false,
      isLoadingWorkflow: false,
      workflowNodes: [],
      activeStep: 0
    };
  },
  watch: {
    show(newValue) {
      if (newValue) {
        this.fetchWorkflowData();
      }
    }
  },
  computed: {
    title() {
      return `创建调度任务: ${this.sidebarTitle}`;
    },
    caseDescription() {
      if (!this.activeCaseData) return '';
      const data = this.activeCaseData;
      const dict = this.dict || {};
      const caseType = (dict.case_type && dict.case_type[data.case_type]) || data.case_type || '--';
      const caseLevel = (dict.case_level && dict.case_level[data.case_level]) || data.case_level || '--';
      
      const details = [
        `事件类型: ${caseType}`,
        `事件时间: ${data.case_time || '--'}`,
        `事件级别: ${caseLevel}`,
        `报告人: ${data.reporter_name || '--'}`,
        `联系电话: ${data.reporter_phone || '--'}`,
        `地址: ${data.case_location || data.location || '--'}`,
        `报告内容: ${data.case_detail || '--'}`
      ];
      
      return details.join('\n');
    },
    personDescription() {
      if (!this.selectedPersons.length) return '无';
      return this.selectedPersons.map(p => `${p.person_name} (${p.position || '未知职位'}) - ${p.phone}`).join('; ');
    },
    thingDescription() {
      if (!this.selectedThings.length) return '无';
      return this.selectedThings.map(t => t.things_name).join('; ');
    },
    vehicleDescription() {
      if (!this.selectedVehicles.length) return '无';
      return this.selectedVehicles.map(v => `${v.vehicle_name} (${v.plate_number}) - ${v.driver_phone}`).join('; ');
    }
  },
  methods: {
    closePanel() {
      this.$emit('close');
    },
    async sendDispatchCommand() {
      this.$message.success('调度指令已下发');

      const eventId = this.activeCaseData && this.activeCaseData.id;
      if (eventId) {
        try {
          const baseUrl = process.env.VUE_APP_API_BASE_URL;
          const executeResponse = await axios.post(`${baseUrl}/overflow/workflowInstance/executeByEventId/${eventId}`, {
            result: 'pass'
          });

          if (executeResponse.data && executeResponse.data.code === 200) {
            await axios.get(`${baseUrl}/overflow/workflowInstance/finish/${eventId}`);
            // 事件流程记录
            let handleParts = [];
            if (this.selectedPersons && this.selectedPersons.length > 0) {
              handleParts.push(this.personDescription);
            }
            if (this.selectedVehicles && this.selectedVehicles.length > 0) {
              handleParts.push(this.vehicleDescription);
            }
            let handleContent = handleParts.join('，');
            if (this.selectedThings && this.selectedThings.length > 0) {
              handleContent += (handleContent ? '，' : '') + `携带${this.thingDescription}`;
            }
            if (handleContent) {
              handleContent += '赶往现场进行处置。';
            } else {
              handleContent = '已派单赶往现场进行处置。';
            }

            await axios.post(`${baseUrl}/overflow/record/node`, {
              caseId: eventId,
              handleContent: '调度' + handleContent,
              operator: '大屏调度'
            });

            this.$message.success('事件状态已更新');
            this.$emit('close-all');
          }
        } catch (error) {
          console.error('Error executing workflow event:', error);
          this.$message.error('流程执行失败');
        }
      }
    },
    startGroupMeeting() {
      this.groupMeetingDialogVisible = true;
    },
    async fetchWorkflowData() {
      if (!this.activeCaseData || !this.activeCaseData.id) return;
      this.isLoadingWorkflow = true;
      try {
        const baseUrl = process.env.VUE_APP_API_BASE_URL;
        const listResponse = await axios.get(`${baseUrl}/overflow/workflowInstance/list?businessKey=${this.activeCaseData.id}`);
        
        if (listResponse.data && listResponse.data.rows && listResponse.data.rows.length > 0) {
          const instanceId = listResponse.data.rows[0].id;
          const progressResponse = await axios.get(`${baseUrl}/overflow/workflowInstance/progress/${instanceId}`);
          
          if (progressResponse.data && progressResponse.data.data) {
            const { graphData, nodeStatus } = progressResponse.data.data;
            
            // 构建邻接表
            const adjacencyList = {};
            graphData.edges.forEach(edge => {
              if (!adjacencyList[edge.sourceNodeId]) adjacencyList[edge.sourceNodeId] = [];
              adjacencyList[edge.sourceNodeId].push(edge.targetNodeId);
            });

            // 找出所有 active 节点及其可达的后续节点
            const activeNodeIds = Object.keys(nodeStatus).filter(id => nodeStatus[id] === 'active');
            const reachableNodeIds = new Set();
            const queue = [...activeNodeIds];
            
            while (queue.length > 0) {
              const current = queue.shift();
              if (adjacencyList[current]) {
                adjacencyList[current].forEach(neighbor => {
                  if (!reachableNodeIds.has(neighbor)) {
                    reachableNodeIds.add(neighbor);
                    queue.push(neighbor);
                  }
                });
              }
            }

            // 过滤可见节点：有状态的（已完成/进行中）或者从进行中节点可达的
            const visibleNodes = graphData.nodes
              .filter(node => {
                if (node.type === 'start') return false;
                const status = nodeStatus[node.id];
                // 如果节点有状态，或者它是从 active 节点可达的未来节点，则显示
                return (status === 'completed' || status === 'active' || reachableNodeIds.has(node.id));
              })
              .sort((a, b) => a.x - b.x);

            let activeIndex = -1;
            this.workflowNodes = visibleNodes.map((node, index) => {
              const status = nodeStatus[node.id];
              let stepStatus = 'wait';
              if (status === 'completed') {
                stepStatus = 'success';
              } else if (status === 'active') {
                stepStatus = 'process';
                activeIndex = index;
              }
              return { ...node, status: stepStatus };
            });

            this.activeStep = activeIndex !== -1 ? activeIndex : visibleNodes.length;
          }
        }
      } catch (error) {
        console.error("Error fetching workflow data:", error);
        this.$message.error("获取流程进度失败");
      } finally {
        this.isLoadingWorkflow = false;
      }
    }
  }
}
</script>

<style scoped>
.dispatch-task-panel {
  position: fixed;
  top: 70px;
  right: 740px; /* Positioned to the left of the main panel */
  width: 600px;
  height: calc(100% - 100px);
  background: rgba(13, 33, 62, 0.95);
  border: 1px solid #00bcff;
  color: white;
  z-index: 999998;
  display: flex;
  flex-direction: column;
  box-shadow: -5px 0 25px rgba(0, 188, 255, 0.2);
  border-radius: 4px;
  pointer-events: all;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 15px;
  background: rgba(0, 188, 255, 0.2);
  flex-shrink: 0;
}

.panel-header h3 {
  margin: 0;
  font-size: 16px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.panel-header .close-btn {
  cursor: pointer;
  font-size: 24px;
}

.panel-content {
  padding: 15px;
  flex-grow: 1;
  overflow-y: auto;
}

.workflow-container {
  margin: 10px 0;
  padding: 10px 0;
  overflow-x: auto;
}

.workflow-container >>> .el-step__title {
  font-size: 12px;
  line-height: 1.2;
  white-space: nowrap;
}

/* 正在进行的步骤样式优化：橙色显示 */
.workflow-container >>> .el-step__head.is-process {
  color: #ff9900;
  border-color: #ff9900;
}

.workflow-container >>> .el-step__title.is-process {
  color: #ff9900;
  font-weight: bold;
}

.workflow-container >>> .el-step__main .el-step__description.is-process {
  color: #ff9900;
}

.panel-content >>> .el-alert {
  margin-bottom: 15px;
  text-align: left;
}

.panel-content >>> .el-alert--info {
  background-color: rgba(0, 188, 255, 0.1);
  border: 1px solid rgba(0, 188, 255, 0.3);
}

.panel-content >>> .el-alert--warning {
    background-color: rgba(230, 162, 60, 0.1);
    border: 1px solid rgba(230, 162, 60, 0.3);
}

.panel-content >>> .el-alert__title {
  color: #00bcff;
  font-size: 16px;
  font-weight: bold;
}

.panel-content >>> .el-alert--warning .el-alert__title {
    color: #E6A23C;
}

.panel-content >>> .el-alert--success .el-alert__title {
    color: #67C23A;
}


.panel-content >>> .el-alert__description {
  color: #ccc;
  line-height: 1.6;
  white-space: pre-wrap;
}

.panel-footer {
  flex-shrink: 0;
  padding: 15px;
  border-top: 1px solid rgba(0, 188, 255, 0.2);
  text-align: center;
}

</style>
