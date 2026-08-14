// CommonJS, because Node tooling still runs on it.
const path = require("path");

module.exports = {
  // 1 - where the dependency graph starts
  entry: "./src/app.tsx",

  // 2 - where the bundle lands
  output: {
    path: path.resolve(__dirname, "build"),
    filename: "app.js",
    clean: true,
  },

  // How webpack turns "./menu" into a real file on disk
  resolve: {
    extensions: [".tsx", ".ts", ".jsx", ".js"],
  },

  // 3 - loaders: make every file into JavaScript
  module: {
    rules: [
      {
        test: /\.[jt]sx?$/,
        exclude: /node_modules/,
        use: "babel-loader",
      },
    ],
  },

  // Map the bundle back to your original source in devtools
  devtool: "source-map",
};
