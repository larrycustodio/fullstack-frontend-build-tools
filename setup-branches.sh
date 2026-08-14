#!/usr/bin/env bash
#
# One-time setup for the workshop repo.
#
#   bash setup-branches.sh
#
# Commits the template onto master, then builds the `solution` branch on top.
# Does NOT push - the push commands are printed at the end for you to run.
#
# Safe to re-run: it stops if `solution` already exists.

set -euo pipefail
cd "$(dirname "$0")"

echo "==> Clearing any stale git lock"
rm -f .git/index.lock

if git rev-parse --verify --quiet solution >/dev/null; then
  echo "!! Branch 'solution' already exists. Delete it first if you want to rebuild:"
  echo "     git branch -D solution"
  exit 1
fi

echo "==> Committing the template onto master"
git add -A
# Drop the Best-README-Template leftovers
git rm -f --ignore-unmatch -q BLANK_README.md images/logo.png images/screenshot.png || true
rm -rf images

git commit -q -m "Workshop template: Frank's Hotdog Stand, step 0 baseline

Replaces the Best-README-Template boilerplate with the actual workshop.

Three files, no build step, no configs. package.json declares every dependency
for all eight steps so 'yarn' installs once and nobody waits on the network
mid-session. Attendees write webpack.config.js, babel.config.js, tsconfig.json
and eslint.config.mjs themselves as the workshop progresses."

echo "==> Creating the solution branch"
git checkout -q -b solution

# --- index.html now mounts React and points at the bundle -------------------
cat > index.html <<'HTML'
<!DOCTYPE html>
<html>
  <head>
    <meta charset="utf-8" />
    <title>Frank's Hotdog Stand</title>
    <link rel="stylesheet" href="styles.css" />
  </head>
  <body>
    <div id="root"></div>

    <!-- Step 2 onward: a plain script again, pointing at webpack's output. -->
    <script src="build/app.js"></script>
  </body>
</html>
HTML

rm -f app.js
mkdir -p src

# --- webpack ----------------------------------------------------------------
cat > webpack.config.js <<'JS'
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
JS

# --- babel ------------------------------------------------------------------
cat > babel.config.js <<'JS'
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
JS

# --- typescript -------------------------------------------------------------
cat > tsconfig.json <<'JSON'
{
  "compilerOptions": {
    "noEmit": true,
    "target": "ESNext",
    "module": "ESNext",
    "moduleResolution": "bundler",
    "jsx": "react-jsx",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true,
    "isolatedModules": true,
    "resolveJsonModule": true,
    "allowJs": true
  },
  "include": ["src"],
  "exclude": ["node_modules", "build"]
}
JSON

# --- eslint -----------------------------------------------------------------
cat > eslint.config.mjs <<'MJS'
import js from "@eslint/js";
import tseslint from "typescript-eslint";
import globals from "globals";

export default [
  { ignores: ["build/**", "node_modules/**"] },

  js.configs.recommended,
  ...tseslint.configs.recommended,

  {
    files: ["**/*.{js,jsx,ts,tsx}"],
    languageOptions: {
      ecmaVersion: "latest",
      sourceType: "module",
      parserOptions: { ecmaFeatures: { jsx: true } },
      globals: { ...globals.browser },
    },
    rules: {
      "no-console": ["error", { allow: ["warn", "error", "info"] }],
      "use-isnan": "error",
      "no-const-assign": "error",
    },
  },

  // Config files are CommonJS and run in Node, not the browser.
  {
    files: ["webpack.config.js", "babel.config.js"],
    languageOptions: {
      sourceType: "commonjs",
      globals: { ...globals.node },
    },
  },
];
MJS

# --- prettier ---------------------------------------------------------------
printf '{}\n' > .prettierrc

# --- source -----------------------------------------------------------------
cat > src/money.ts <<'TS'
export function formatPrice(amount: number): string {
  return `$${amount.toFixed(2)}`;
}
TS

cat > src/menu.ts <<'TS'
export interface MenuItem {
  id: string;
  name: string;
  price: number;
}

export const MENU: MenuItem[] = [
  { id: "classic", name: "Classic Dog", price: 3.5 },
  { id: "chili", name: "Chili Dog", price: 5.0 },
  { id: "veggie", name: "Veggie Dog", price: 4.25 },
];
TS

cat > src/OrderRow.tsx <<'TSX'
import { formatPrice } from "./money";
import type { MenuItem } from "./menu";

interface Props {
  item: MenuItem;
  onSell: (id: string) => void;
}

export function OrderRow({ item, onSell }: Props) {
  return (
    <tr onClick={() => onSell(item.id)}>
      <td>{item.name}</td>
      <td>{formatPrice(item.price)}</td>
    </tr>
  );
}
TSX

cat > src/app.tsx <<'TSX'
import { useState } from "react";
import { createRoot } from "react-dom/client";
import { sumBy } from "lodash";

import { MENU } from "./menu";
import { formatPrice } from "./money";
import { OrderRow } from "./OrderRow";

function App() {
  const [sold, setSold] = useState<string[]>([]);

  const revenue = sumBy(sold, (id) => MENU.find((m) => m.id === id)?.price ?? 0);

  return (
    <div>
      <h1 id="banner">Frank&apos;s Hotdog Stand</h1>
      <p id="tally">
        {sold.length} dogs sold today &mdash; {formatPrice(revenue)}
      </p>
      <table>
        <tbody>
          {MENU.map((item) => (
            <OrderRow
              key={item.id}
              item={item}
              onSell={(id) => setSold((prev) => [...prev, id])}
            />
          ))}
        </tbody>
      </table>
    </div>
  );
}

const container = document.getElementById("root");
if (!container) throw new Error("Missing #root");

createRoot(container).render(<App />);
TSX

git add -A
git commit -q -m "Solution: the finished toolchain

Every config the workshop builds up, plus the React + TypeScript source it
compiles. Steps 2-6 of the lab, complete:

  webpack.config.js   entry / output / resolve / babel-loader / source maps
  babel.config.js     preset-env + preset-react + preset-typescript
  tsconfig.json       noEmit - type checking only, babel owns output
  eslint.config.mjs   flat config, js + typescript-eslint recommended
  .prettierrc         defaults, deliberately

Step 7 (swapping these for canopy-webpack-config / babel-preset-canopy /
eslint-config-canopy) is intentionally NOT applied here, so this branch stays
runnable without Canopy registry access. See README step 7 for the diff."

git checkout -q master

echo
echo "=============================================================="
git --no-pager log --oneline --graph --all
echo
git --no-pager diff --stat master solution
echo "=============================================================="
echo
echo "You are on master. Verify the solution branch actually builds:"
echo
echo "    yarn"
echo "    git checkout solution"
echo "    yarn build && yarn types && yarn lint"
echo "    git checkout master"
echo
echo "Then push both branches:"
echo
echo "    git push -u origin master"
echo "    git push -u origin solution"
echo
