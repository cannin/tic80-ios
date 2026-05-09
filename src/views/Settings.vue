<template>
  <div
    class="min-h-screen w-full bg-oled-dark text-white p-6 pt-16 overflow-y-auto no-scrollbar"
  >
    <div class="flex items-center gap-4 mb-8">
      <button
        @click="$router.back()"
        class="w-10 h-10 rounded-full bg-white/10 flex items-center justify-center active:bg-white/20 transition-all"
      >
        <svg
          xmlns="http://www.w3.org/2000/svg"
          class="h-6 w-6 text-white/80"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path
            stroke-linecap="round"
            stroke-linejoin="round"
            stroke-width="2"
            d="M15 19l-7-7 7-7"
          />
        </svg>
      </button>
      <h1
        class="font-tic-crisp text-white drop-shadow-md text-[clamp(1.5rem,5vw,3rem)]"
      >
        Settings
      </h1>
    </div>

    <div class="space-y-8 max-w-2xl mx-auto">
      <section>
        <div class="space-y-3">
          <button
            v-for="item in settingsItems"
            :key="item.id"
            @click="item.action"
            class="w-full flex items-center justify-between p-4 bg-white/5 rounded-xl border border-white/5 active:bg-white/10 transition-all cursor-pointer select-none"
          >
            <div class="flex flex-col text-left">
              <span class="text-white font-medium">{{ item.label }}</span>
              <span class="text-xs text-white/40 mt-1">{{
                item.subtext
              }}</span>
            </div>

            <div
              class="w-12 h-7 rounded-full transition-colors relative"
              :class="item.value ? 'bg-purple-500' : 'bg-white/10'"
            >
              <div
                class="absolute top-1 left-1 w-5 h-5 bg-white rounded-full transition-transform shadow-sm"
                :class="item.value ? 'translate-x-5' : 'translate-x-0'"
              ></div>
            </div>
          </button>
        </div>
      </section>

      <section class="pt-8 flex flex-col items-center opacity-30">
        <p class="text-[10px] font-mono uppercase tracking-widest">
          Tios80 v1.0.0
        </p>
      </section>
    </div>
  </div>
</template>

<script setup>
import { computed } from "vue";
import { storeToRefs } from "pinia";
import { useLibraryStore } from "../stores/library";

const libraryStore = useLibraryStore();
const { swapButtons, useJoystick, fullscreen } = storeToRefs(libraryStore);
const { toggleSwapButtons, toggleJoystick, toggleFullscreen } = libraryStore;

const settingsItems = computed(() => [
  {
    id: "swap",
    label: "Swap Action Buttons",
    subtext: "Switch the O/X button positions",
    value: swapButtons.value,
    action: toggleSwapButtons,
  },
  {
    id: "joystick",
    label: "Virtual Joystick",
    subtext: "Toggle between virtual joystick and D-pad",
    value: useJoystick.value,
    action: toggleJoystick,
  },
  {
    id: "fullscreen",
    label: "Fullscreen",
    subtext: "Hide on-screen controls",
    value: fullscreen.value,
    action: toggleFullscreen,
  },
]);
</script>
