import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    include: ["src/**/*.test.ts"],
    // Several tests spawn the release, marketplace and Alchemy CLIs. Their startup waits on the
    // network (Corepack fetching pnpm into a release build home, Alchemy's startup check), which
    // took 6-13 s on a slow link and failed release offline checks at vitest's 5 s default.
    testTimeout: 30_000,
  },
});
