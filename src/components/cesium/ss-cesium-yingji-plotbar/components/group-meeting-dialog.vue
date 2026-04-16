<template>
  <el-dialog
    title="一键组会"
    :visible.sync="dialogVisible"
    fullscreen
    @close="handleClose"
    append-to-body
    custom-class="group-meeting-dialog"
  >
    <div class="meeting-container">
      <div class="main-video">
        <div class="participant-video">
          <div class="video-placeholder"></div>
          <div class="participant-name">{{ mainSpeaker.person_name || mainSpeaker.name }}</div>
        </div>
      </div>
      <div class="participants-list">
        <div class="participant-video-sm" v-for="(p, index) in participants" :key="p.id" @click="swapMainVideo(p, index)">
          <div class="video-placeholder-sm"></div>
          <div class="participant-name-sm">
            {{ p.person_name || p.name }}
            <span v-if="p.position">({{ p.position }})</span>
          </div>
        </div>
      </div>
      <div class="control-bar">
        <el-button icon="el-icon-microphone" circle title="静音"></el-button>
        <el-button icon="el-icon-turn-off-microphone" circle title="全体静音"></el-button>
        <el-button icon="el-icon-video-camera" circle title="开启/关闭摄像头"></el-button>
        <el-button icon="el-icon-user-solid" circle title="邀请成员"></el-button>
        <el-button type="danger" icon="el-icon-phone-outline" circle @click="dialogVisible = false" title="挂断"></el-button>
      </div>
    </div>
  </el-dialog>
</template>

<script>
export default {
  name: 'GroupMeetingDialog',
  props: {
    visible: {
      type: Boolean,
      default: false
    },
    initialParticipants: {
      type: Array,
      default: () => []
    }
  },
  data() {
    return {
      dialogVisible: this.visible,
      mainSpeaker: { id: 0, name: '调度中心' },
      participants: []
    };
  },
  watch: {
    visible(newVal) {
      this.dialogVisible = newVal;
      if (newVal) {
        this.participants = [...this.initialParticipants];
        this.mainSpeaker = { id: 0, name: '调度中心' };
      }
    }
  },
  methods: {
    handleClose() {
      this.$emit('close');
    },
    swapMainVideo(participant, index) {
      const currentMainSpeaker = this.mainSpeaker;
      this.mainSpeaker = participant;
      this.participants.splice(index, 1, currentMainSpeaker);
    }
  }
};
</script>

<style scoped>
.group-meeting-dialog .el-dialog__body {
  padding: 0;
  background-color: #333;
  height: calc(100vh - 54px);
}

.meeting-container {
  display: flex;
  height: 100%;
  flex-direction: column;
  background-color: #000;
}

.main-video {
  flex: 1;
  min-height: 0;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 15px;
}

.participant-video {
  position: relative;
  width: 100%;
  height: 100%;
  display: flex;
  justify-content: center;
  align-items: center;
}

.video-placeholder {
  width: 100%;
  height: 100%;
  max-width: 1000px;
  aspect-ratio: 16 / 9;
  background-color: #1a1a1a;
  border: 1px solid #444;
  border-radius: 8px;
}

.participant-name {
  position: absolute;
  bottom: 15px;
  left: 15px;
  background-color: rgba(0, 0, 0, 0.6);
  color: #fff;
  padding: 8px 12px;
  border-radius: 5px;
  font-size: 16px;
}

.participants-list {
  flex-shrink: 0;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 10px;
  background-color: #2b2b2b;
  overflow-x: auto;
  min-height: 160px;
}

.participant-video-sm {
  margin: 0 8px;
  position: relative;
  cursor: pointer;
}

.video-placeholder-sm {
  width: 180px;
  height: 135px;
  background-color: #1a1a1a;
  border: 1px solid #444;
  border-radius: 8px;
  transition: transform 0.2s ease;
}

.participant-video-sm:hover .video-placeholder-sm {
  transform: scale(1.05);
  border-color: #00bcff;
}

.participant-name-sm {
  position: absolute;
  bottom: 8px;
  left: 8px;
  font-size: 14px;
  background-color: rgba(0, 0, 0, 0.6);
  color: #fff;
  padding: 4px 8px;
  border-radius: 3px;
  white-space: nowrap;
}

.control-bar {
  flex-shrink: 0;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 15px;
  background-color: #2b2b2b;
}

.control-bar .el-button {
  margin: 0 12px;
  font-size: 20px;
}
</style>
