<template>
  <div
    class="relative h-screen w-screen overflow-hidden bg-black select-none flex flex-col landscape:flex-row landscape:items-stretch portrait:pt-[max(env(safe-area-inset-top),30px)] touch-none overscroll-none"
  >
    <div
      class="game-zone flex-none w-full aspect-square relative flex items-center justify-center overflow-hidden landscape:flex-1 landscape:aspect-[4/3] landscape:h-full landscape:w-auto landscape:max-w-full pointer-events-none z-10"
      :class="{ '!h-full !w-full !aspect-auto': fullscreen }"
    >
      <div
        class="relative flex items-center justify-center p-1 w-full h-full aspect-square pointer-events-auto"
        :class="{ '!p-0': fullscreen }"
      >
        <canvas
          class="aspect-square w-full h-full object-contain image-pixelated rounded-sm shadow-2xl bg-black"
          width="240"
          height="136"
        ></canvas>

        <div
          class="absolute inset-0 bg-black/60 backdrop-blur-xl z-[60] flex items-center justify-center"
        >
          <div
            class="flex flex-col gap-4 text-center p-8 landscape:p-4 landscape:gap-2 w-full max-w-xs max-h-screen overflow-y-auto"
          >
            <h2
              class="text-[clamp(1.5rem,5vw,2.5rem)] font-bold text-white mb-1 landscape:mb-1 tracking-widest drop-shadow-md font-tic"
            >
              {{ title }}
            </h2>
            <p class="text-white/50 text-xs leading-relaxed">
              {{ statusMessage }}
            </p>

            <button
              v-for="btn in menuButtons"
              :key="btn.label"
              @click="triggerMenuAction(btn.action)"
              class="px-8 py-3 landscape:py-1 landscape:px-4 landscape:text-sm rounded-xl font-medium tracking-wider transition-colors w-full backdrop-blur-md focus:ring-4 focus:ring-white/50 outline-none font-tic uppercase text-[clamp(0.8rem,4vw,1rem)] bg-white/10 text-white hover:bg-white/20"
              :class="{ 'border border-red-500/30': btn.action === 'exit' }"
            >
              {{ btn.label }}
            </button>
          </div>
        </div>
      </div>
    </div>

    <div
      v-if="!fullscreen"
      class="controller-zone flex-1 relative w-full bg-black/90 backdrop-blur-xl landscape:absolute landscape:inset-0 landscape:bg-transparent landscape:backdrop-blur-none landscape:pointer-events-none z-20"
    >
      <VirtualController @menu="relaunch" />
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from "vue";
import { storeToRefs } from "pinia";
import { useRoute, useRouter } from "vue-router";
import VirtualController from "../components/VirtualController.vue";
import { ticLibraryManager } from "../services/TicLibraryManager";
import { openTicCart } from "../services/TicNative";
import { useLibraryStore } from "../stores/library";

const router = useRouter();
const route = useRoute();
const { fullscreen } = storeToRefs(useLibraryStore());
const statusMessage = ref("Preparing native TIC-80...");

const activeGame = computed(() =>
  ticLibraryManager.games.find((game) => game.filename === route.query.cart),
);
const title = computed(() => activeGame.value?.name || "TIC-80");

const menuButtons = [
  { label: "launch", action: "launch" },
  { label: "library", action: "exit" },
];

onMounted(relaunch);

async function relaunch() {
  const result = await openTicCart(activeGame.value);
  statusMessage.value =
    result?.message ||
    (result?.opened ? "TIC-80 is opening." : "TIC-80 launch bridge is ready.");
}

function triggerMenuAction(action) {
  if (action === "launch") relaunch();
  if (action === "exit") router.push("/");
}
</script>

<style>
.image-pixelated {
  image-rendering: pixelated;
  image-rendering: crisp-edges;
}

@media (min-aspect-ratio: 0.95) and (max-aspect-ratio: 1.05) {
  .portrait\:pt-\[max\(env\(safe-area-inset-top\)\,30px\)\] {
    padding-top: 0 !important;
  }
}
</style>
