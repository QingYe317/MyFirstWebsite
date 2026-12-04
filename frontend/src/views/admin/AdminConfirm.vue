<script setup>
import { confirmState, resolveConfirm } from './ui'
</script>

<template>
  <transition name="adm-fade">
    <div v-if="confirmState.open" class="adm-overlay" @click.self="resolveConfirm(false)">
      <div class="adm-dialog is-narrow" role="dialog" aria-modal="true">
        <div class="adm-dialog-head">
          <h3>{{ confirmState.title }}</h3>
        </div>
        <div class="adm-dialog-body">
          <p class="adm-confirm-text">{{ confirmState.message }}</p>
        </div>
        <div class="adm-dialog-foot">
          <button type="button" class="adm-btn adm-btn-ghost" @click="resolveConfirm(false)">取消</button>
          <button
            type="button"
            class="adm-btn"
            :class="confirmState.danger ? 'adm-btn-danger-solid' : 'adm-btn-primary'"
            @click="resolveConfirm(true)"
          >
            确定
          </button>
        </div>
      </div>
    </div>
  </transition>
</template>
