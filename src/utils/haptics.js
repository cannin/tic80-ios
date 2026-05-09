import { Haptics, ImpactStyle } from "@capacitor/haptics";

const isEnabled = () => {
  return localStorage.getItem("tios80_haptics_enabled") === "true";
};

export const haptics = {
  impact: async (style = ImpactStyle.Light) => {
    if (!isEnabled()) return;
    try {
      await Haptics.impact({ style });
    } catch (e) {
      // # fail silently on non-supported devices
    }
  },

  success: async () => {
    if (!isEnabled()) return;
    try {
      await Haptics.notification({ type: "SUCCESS" });
    } catch (e) {}
  },

  error: async () => {
    if (!isEnabled()) return;
    try {
      await Haptics.notification({ type: "ERROR" });
    } catch (e) {}
  },
};
