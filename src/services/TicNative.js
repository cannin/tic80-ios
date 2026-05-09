import { Capacitor, registerPlugin } from "@capacitor/core";

export const TIC80Native = registerPlugin("TIC80Native");

export async function openTicCart(game) {
  if (!game) {
    return { opened: false, message: "No cartridge selected." };
  }

  if (!Capacitor.isNativePlatform()) {
    return {
      opened: false,
      message: "Native TIC-80 launches only inside the iOS app.",
    };
  }

  try {
    return await TIC80Native.openCart({
      filename: game.filename,
      path: game.path,
    });
  } catch (error) {
    return {
      opened: false,
      message:
        error?.message ||
        "The native TIC-80 bridge is not linked into this build yet.",
    };
  }
}
