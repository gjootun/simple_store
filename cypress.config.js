const { defineConfig } = require("cypress");

// Feature 5.5: end-to-end tests that drive a real browser against the running store.
// Start the app first (bin/rails server, with the database seeded), then run:
//   npx cypress run        (headless)   or   npx cypress open
module.exports = defineConfig({
  e2e: {
    baseUrl: process.env.CYPRESS_BASE_URL || "http://localhost:3000",
    supportFile: false,
    video: false,
  },
});
