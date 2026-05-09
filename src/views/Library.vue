<template>
  <div
    class="min-h-screen bg-tic-gradient relative no-scrollbar transition-colors overflow-y-auto"
  >
    <input
      ref="fileInput"
      type="file"
      multiple
      accept=".tic"
      class="hidden"
      @change="handleFileImport"
    />

    <div
      class="relative z-10 p-6 pt-16 pb-32 max-w-7xl mx-auto w-full min-h-[calc(100vh+1px)]"
    >
      <div class="flex flex-col gap-6 mb-8 px-2 !relative !z-[100]">
        <div class="flex justify-between items-center mb-1">
          <div class="flex flex-col">
            <h1
              class="font-tic-crisp text-white drop-shadow-md text-[clamp(1.5rem,5vw,3rem)]"
            >
              Tios80
            </h1>
            <span
              class="text-xs font-medium text-white/40 tracking-wider uppercase mt-1"
            >
              {{ filteredGames.length }} Cartridges
            </span>
          </div>

          <div class="flex gap-3">
            <button
              aria-label="Import TIC-80 cartridge"
              @click="triggerImport"
              class="w-10 h-10 rounded-full bg-white/10 border border-white/20 flex items-center justify-center backdrop-blur-md active:bg-white/20 transition-all hover:scale-105"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                class="w-5 h-5 text-white/80"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M12 4v16m8-8H4"
                />
              </svg>
            </button>

            <button
              aria-label="Open TIC-80 project"
              @click="openProjectLink"
              class="w-10 h-10 rounded-full bg-white/10 border border-white/20 flex items-center justify-center backdrop-blur-md active:bg-white/20 transition-all hover:scale-105"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                class="w-5 h-5 text-white/80"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M13.828 10.172a4 4 0 010 5.656l-2.829 2.829a4 4 0 01-5.656-5.657l1.414-1.414"
                />
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M10.172 13.828a4 4 0 010-5.656l2.829-2.829a4 4 0 015.656 5.657l-1.414 1.414"
                />
              </svg>
            </button>

            <button
              aria-label="Settings"
              @click="$router.push('/settings')"
              class="w-10 h-10 rounded-full bg-white/10 border border-white/20 flex items-center justify-center backdrop-blur-md active:bg-white/20 transition-all hover:scale-105"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                class="w-5 h-5 text-white/80"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M10.325 4.317c.426-1.756 2.924-1.756 3.35 0a1.724 1.724 0 002.573 1.066c1.543-.94 3.31.826 2.37 2.37a1.724 1.724 0 001.065 2.572c1.756.426 1.756 2.924 0 3.35a1.724 1.724 0 00-1.066 2.573c.94 1.543-.826 3.31-2.37 2.37a1.724 1.724 0 00-2.572 1.065c-.426 1.756-2.924 1.756-3.35 0a1.724 1.724 0 00-2.573-1.066c-1.543.94-3.31-.826-2.37-2.37a1.724 1.724 0 00-1.065-2.572c-1.756-.426-1.756-2.924 0-3.35a1.724 1.724 0 001.066-2.573c-.94-1.543.826-3.31 2.37-2.37.996.608 2.296.07 2.572-1.065z"
                />
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"
                />
              </svg>
            </button>
          </div>
        </div>

        <div class="flex gap-3">
          <div class="relative flex-1 group">
            <div
              class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none"
            >
              <svg
                class="h-4 w-4 text-white/40 group-focus-within:text-purple-400 transition-colors"
                xmlns="http://www.w3.org/2000/svg"
                viewBox="0 0 20 20"
                fill="currentColor"
              >
                <path
                  fill-rule="evenodd"
                  d="M8 4a4 4 0 100 8 4 4 0 000-8zM2 8a6 6 0 1110.89 3.476l4.817 4.817a1 1 0 01-1.414 1.414l-4.816-4.816A6 6 0 012 8z"
                  clip-rule="evenodd"
                />
              </svg>
            </div>
            <input
              v-model="searchQuery"
              type="text"
              class="block w-full pl-10 pr-3 py-2.5 border border-white/10 rounded-xl leading-5 bg-white/5 text-white placeholder-white/30 focus:outline-none focus:bg-white/10 focus:border-purple-500/50 focus:ring-1 focus:ring-purple-500/50 sm:text-sm transition-all"
              placeholder="Search cartridges..."
            />
          </div>

          <button
            @click="refreshLibrary"
            class="min-w-[96px] px-4 bg-white/5 border border-white/10 text-white py-2.5 rounded-xl focus:outline-none focus:bg-white/10 text-sm transition-all"
          >
            Scan
          </button>
        </div>
      </div>

      <transition name="fade">
        <div
          v-if="loading"
          class="flex flex-col items-center justify-center py-20"
        >
          <div
            class="w-8 h-8 rounded-full border-2 border-white/20 border-t-white animate-spin mb-4"
          ></div>
          <span class="text-white/30 text-sm tracking-widest uppercase">
            Scanning
          </span>
        </div>
      </transition>

      <transition name="fade">
        <div
          v-if="!loading && filteredGames.length === 0"
          class="flex flex-col items-center justify-center py-20 text-center"
        >
          <svg
            xmlns="http://www.w3.org/2000/svg"
            class="w-12 h-12 mb-4 opacity-50 text-white pixelated"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              stroke-linecap="round"
              stroke-linejoin="round"
              stroke-width="1.5"
              d="M5 19a2 2 0 01-2-2V7a2 2 0 012-2h4l2 2h4a2 2 0 012 2v1M5 19h14a2 2 0 002-2v-5a2 2 0 00-2-2H9a2 2 0 00-2 2v5a2 2 0 01-2 2z"
            />
          </svg>

          <div class="flex flex-col items-center gap-4 px-6">
            <p class="text-white/60 font-medium">Library Setup</p>
            <p class="text-white/30 text-sm max-w-xs leading-relaxed">
              Import a TIC-80 cartridge above to get started.
            </p>
          </div>
        </div>
      </transition>

      <transition-group
        name="list"
        tag="div"
        class="grid grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-6"
      >
        <div
          v-for="(game, index) in filteredGames"
          :key="game.filename"
          @click="openGame(game)"
          class="group relative aspect-[4/5] rounded-2xl cursor-pointer transition-all duration-500 hover:scale-[1.03] hover:shadow-2xl hover:shadow-purple-500/20"
          :class="{
            '!scale-105 ring-4 ring-purple-500 shadow-2xl z-20':
              focusedIndex === index,
          }"
        >
          <button
            @click.stop="toggleFavorite(game)"
            class="absolute -top-2 -right-2 z-20 rounded-full p-1.5 shadow-lg transition-colors"
            :class="
              favorites.has(game.filename)
                ? 'bg-pink-500 text-white'
                : 'bg-gray-500/80 text-white/50'
            "
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-3 w-3"
              viewBox="0 0 20 20"
              fill="currentColor"
            >
              <path
                fill-rule="evenodd"
                d="M3.172 5.172a4 4 0 015.656 0L10 6.343l1.172-1.171a4 4 0 115.656 5.656L10 17.657l-6.828-6.829a4 4 0 010-5.656z"
                clip-rule="evenodd"
              />
            </svg>
          </button>

          <div
            class="absolute inset-0 bg-white/5 backdrop-blur-xl border border-white/10 rounded-2xl overflow-hidden shadow-lg z-0"
          >
            <div
              class="w-full h-full flex items-center justify-center bg-gradient-to-br from-white/10 via-purple-500/10 to-transparent"
            >
              <span class="font-tic text-[clamp(1.75rem,8vw,3rem)]">tic</span>
            </div>

            <div
              class="absolute bottom-0 inset-x-0 p-4 bg-gradient-to-t from-black/90 via-black/60 to-transparent pt-12"
            >
              <h3
                class="text-white font-medium text-sm truncate drop-shadow-md transform transition-transform translate-y-1 group-hover:translate-y-0"
              >
                {{ game.name }}
              </h3>
            </div>
          </div>
        </div>
      </transition-group>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from "vue";
import { useRouter } from "vue-router";
import { useToast } from "../composables/useToast";
import { ticLibraryManager } from "../services/TicLibraryManager";

const router = useRouter();
const { showToast } = useToast();
const fileInput = ref(null);
const games = ref([]);
const favorites = ref(new Set());
const focusedIndex = ref(-1);
const loading = ref(true);
const searchQuery = ref("");

const filteredGames = computed(() => {
  const query = searchQuery.value.trim().toLowerCase();
  const sorted = [...games.value].sort((a, b) => {
    const aFavorite = favorites.value.has(a.filename) ? 0 : 1;
    const bFavorite = favorites.value.has(b.filename) ? 0 : 1;
    return aFavorite - bFavorite || a.name.localeCompare(b.name);
  });

  if (!query) return sorted;
  return sorted.filter((game) => game.name.toLowerCase().includes(query));
});

onMounted(refreshLibrary);

async function refreshLibrary() {
  loading.value = true;
  games.value = await ticLibraryManager.init();
  favorites.value = new Set(ticLibraryManager.favorites);
  loading.value = false;
}

function triggerImport() {
  fileInput.value?.click();
}

async function handleFileImport(event) {
  const imported = await ticLibraryManager.importFiles(event.target.files || []);
  event.target.value = "";

  await refreshLibrary();
  showToast(imported.length ? "Imported" : "No .tic files found");
}

function openGame(game) {
  router.push({ name: "player", query: { cart: game.filename } });
}

function toggleFavorite(game) {
  ticLibraryManager.toggleFavorite(game.filename);
  favorites.value = new Set(ticLibraryManager.favorites);
}

function openProjectLink() {
  ticLibraryManager.openProjectLink();
}
</script>
