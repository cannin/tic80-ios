import { defineStore } from "pinia";
import { ref } from "vue";
import { DEFAULT_KEYMAP } from "../services/InputManager";

const PREFIX = "tios80";

function getBoolean(key, defaultValue) {
  const raw = localStorage.getItem(`${PREFIX}_${key}`);
  return raw === null ? defaultValue : raw === "true";
}

export const useLibraryStore = defineStore("library", () => {
  const swapButtons = ref(getBoolean("swap_buttons", false));
  const useJoystick = ref(getBoolean("use_joystick", true));
  const hapticsEnabled = ref(getBoolean("haptics_enabled", false));
  const fullscreen = ref(getBoolean("fullscreen", false));
  const keymap = ref(loadKeymap());

  function loadKeymap() {
    try {
      return JSON.parse(localStorage.getItem(`${PREFIX}_keymap`) || "null") ?? {
        ...DEFAULT_KEYMAP,
      };
    } catch {
      return { ...DEFAULT_KEYMAP };
    }
  }

  function saveKeymap() {
    localStorage.setItem(`${PREFIX}_keymap`, JSON.stringify(keymap.value));
  }

  function setBoolean(key, value) {
    localStorage.setItem(`${PREFIX}_${key}`, String(value));
  }

  function toggleSwapButtons() {
    swapButtons.value = !swapButtons.value;
    setBoolean("swap_buttons", swapButtons.value);
  }

  function toggleJoystick() {
    useJoystick.value = !useJoystick.value;
    setBoolean("use_joystick", useJoystick.value);
  }

  function toggleHaptics() {
    hapticsEnabled.value = !hapticsEnabled.value;
    setBoolean("haptics_enabled", hapticsEnabled.value);
  }

  function toggleFullscreen() {
    fullscreen.value = !fullscreen.value;
    setBoolean("fullscreen", fullscreen.value);
  }

  function bindKey(code, mask, { append = false } = {}) {
    keymap.value[code] = append ? (keymap.value[code] ?? 0) | mask : mask;
    saveKeymap();
  }

  function unbindKey(code, mask) {
    if (!keymap.value[code]) return;
    keymap.value[code] &= ~mask;
    if (keymap.value[code] === 0) delete keymap.value[code];
    saveKeymap();
  }

  function resetKeymap() {
    keymap.value = { ...DEFAULT_KEYMAP };
    saveKeymap();
  }

  return {
    swapButtons,
    useJoystick,
    hapticsEnabled,
    fullscreen,
    keymap,
    toggleSwapButtons,
    toggleJoystick,
    toggleHaptics,
    toggleFullscreen,
    bindKey,
    unbindKey,
    resetKeymap,
  };
});
