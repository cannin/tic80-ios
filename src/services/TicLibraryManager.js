import { Browser } from "@capacitor/browser";
import { Directory, Filesystem } from "@capacitor/filesystem";

const LIBRARY_KEY = "tios80_library";
const FAVORITES_KEY = "tios80_favorites";
const DOCUMENTS_FOLDER = "Tios80";
const PROJECT_URL = "https://github.com/nesbox/TIC-80";

function isTicFile(name) {
  return name.toLowerCase().endsWith(".tic");
}

function safeFilename(name) {
  return name.replace(/[\\/:*?"<>|]/g, "_");
}

function stripExtension(name) {
  return name.replace(/\.tic$/i, "");
}

function arrayBufferToBase64(buffer) {
  const bytes = new Uint8Array(buffer);
  let binary = "";

  for (const byte of bytes) {
    binary += String.fromCharCode(byte);
  }

  return window.btoa(binary);
}

class TicLibraryManager {
  constructor() {
    this.games = [];
    this.favorites = new Set();
  }

  async init() {
    await this.ensureDocumentsFolder();
    this.loadMetadata();
    await this.scanDocuments();
    return this.games;
  }

  async ensureDocumentsFolder() {
    try {
      await Filesystem.mkdir({
        path: DOCUMENTS_FOLDER,
        directory: Directory.Documents,
        recursive: true,
      });
    } catch (error) {
      if (!String(error?.message || error).includes("exist")) {
        console.warn("[tios80] could not create documents folder", error);
      }
    }
  }

  loadMetadata() {
    try {
      this.games = JSON.parse(localStorage.getItem(LIBRARY_KEY) || "[]");
      this.favorites = new Set(
        JSON.parse(localStorage.getItem(FAVORITES_KEY) || "[]"),
      );
    } catch {
      this.games = [];
      this.favorites = new Set();
    }
  }

  saveMetadata() {
    localStorage.setItem(LIBRARY_KEY, JSON.stringify(this.games));
    localStorage.setItem(FAVORITES_KEY, JSON.stringify([...this.favorites]));
  }

  async scanDocuments() {
    let entries = [];

    try {
      const result = await Filesystem.readdir({
        path: DOCUMENTS_FOLDER,
        directory: Directory.Documents,
      });
      entries = result.files || [];
    } catch (error) {
      console.warn("[tios80] scan failed", error);
    }

    const existing = new Map(this.games.map((game) => [game.filename, game]));

    for (const entry of entries) {
      const filename = typeof entry === "string" ? entry : entry.name;
      if (!isTicFile(filename) || existing.has(filename)) continue;

      existing.set(filename, this.createGame(filename));
    }

    this.games = [...existing.values()].sort((a, b) =>
      a.name.localeCompare(b.name),
    );
    this.saveMetadata();
    return this.games;
  }

  createGame(filename) {
    return {
      filename,
      name: stripExtension(filename),
      path: `${DOCUMENTS_FOLDER}/${filename}`,
      sourceType: "documents",
      addedAt: Date.now(),
    };
  }

  async importFiles(fileList) {
    await this.ensureDocumentsFolder();
    const imported = [];

    for (const file of Array.from(fileList)) {
      if (!isTicFile(file.name)) continue;

      const filename = await this.uniqueFilename(safeFilename(file.name));
      const base64Data = arrayBufferToBase64(await file.arrayBuffer());

      await Filesystem.writeFile({
        path: `${DOCUMENTS_FOLDER}/${filename}`,
        data: base64Data,
        directory: Directory.Documents,
      });

      const game = this.createGame(filename);
      this.upsertGame(game);
      imported.push(game);
    }

    this.saveMetadata();
    return imported;
  }

  async uniqueFilename(filename) {
    let candidate = filename;
    let suffix = 1;

    while (await this.exists(candidate)) {
      const stem = stripExtension(filename);
      candidate = `${stem}-${suffix}.tic`;
      suffix += 1;
    }

    return candidate;
  }

  async exists(filename) {
    try {
      await Filesystem.stat({
        path: `${DOCUMENTS_FOLDER}/${filename}`,
        directory: Directory.Documents,
      });
      return true;
    } catch {
      return false;
    }
  }

  upsertGame(game) {
    const existingIndex = this.games.findIndex(
      (item) => item.filename === game.filename,
    );

    if (existingIndex >= 0) {
      this.games.splice(existingIndex, 1, game);
    } else {
      this.games.push(game);
    }

    this.games.sort((a, b) => a.name.localeCompare(b.name));
  }

  toggleFavorite(filename) {
    if (this.favorites.has(filename)) {
      this.favorites.delete(filename);
    } else {
      this.favorites.add(filename);
    }

    this.saveMetadata();
  }

  isFavorite(filename) {
    return this.favorites.has(filename);
  }

  async deleteGame(filename) {
    try {
      await Filesystem.deleteFile({
        path: `${DOCUMENTS_FOLDER}/${filename}`,
        directory: Directory.Documents,
      });
    } catch (error) {
      console.warn("[tios80] delete failed", error);
    }

    this.games = this.games.filter((game) => game.filename !== filename);
    this.favorites.delete(filename);
    this.saveMetadata();
  }

  async openProjectLink() {
    try {
      await Browser.open({ url: PROJECT_URL });
    } catch {
      window.open(PROJECT_URL, "_blank", "noopener,noreferrer");
    }
  }
}

export const ticLibraryManager = new TicLibraryManager();
export { DOCUMENTS_FOLDER, PROJECT_URL };
