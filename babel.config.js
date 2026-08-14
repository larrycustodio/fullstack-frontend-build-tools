module.exports = {
  presets: [
    [
      "@babel/preset-env",
      {
        targets: "defaults",
        // Leave import/export alone so webpack can tree-shake.
        modules: false,
        bugfixes: true,
      },
    ],
    // Automatic runtime: no `import React` needed in every file.
    ["@babel/preset-react", { runtime: "automatic" }],
    // Strips type annotations. Does NOT check them - that's tsc's job.
    "@babel/preset-typescript",
  ],
};
