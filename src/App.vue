<template>
  <div
    class="antialiased min-h-screen bg-oled-dark text-white selection:bg-purple-500 selection:text-white"
  >
    <RouterView v-slot="{ Component }">
      <transition name="fade" mode="out-in">
        <component :is="Component" />
      </transition>
    </RouterView>

    <Transition name="slide-down">
      <div
        v-if="toast.isVisible.value"
        class="fixed top-20 left-1/2 -translate-x-1/2 z-[100] px-4 py-3 rounded-full shadow-2xl backdrop-blur-md bg-neutral-900/90 border border-white/10 !pointer-events-none"
      >
        <span class="text-white font-medium text-sm tracking-wide">{{
          toast.message.value
        }}</span>
      </div>
    </Transition>
  </div>
</template>

<script setup>
import { onMounted, onUnmounted } from "vue";
import { RouterView } from "vue-router";
import { useToast } from "./composables/useToast";
import { inputManager } from "./services/InputManager";
import { ticLibraryManager } from "./services/TicLibraryManager";

const toast = useToast();

onMounted(async () => {
  inputManager.init();
  await ticLibraryManager.init();
});

onUnmounted(() => {
  inputManager.destroy();
});
</script>

<style>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

.slide-down-enter-active,
.slide-down-leave-active {
  transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
}

.slide-down-enter-from,
.slide-down-leave-to {
  opacity: 0;
  transform: translate(-50%, -150%);
}
</style>
