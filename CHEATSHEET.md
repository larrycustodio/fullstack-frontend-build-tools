# Every command, in order

Keep this open in a second window. `yarn add -D x` → `npm install -D x` if you're on npm.

---

## Setup (once, before step 0)

```bash
git clone https://github.com/larrycustodio/fullstack-frontend-build-tools.git
cd fullstack-frontend-build-tools
yarn
```

All deps for all eight steps install here. Nothing to wait for later.

**Step 7 also needs Canopy registry access:**

- <https://canopy.wiki/books/front-end/page/setting-up-root-certs-allowing-local-overrides>
- <https://canopy.wiki/books/front-end/page/yarn-npm-scopes-for-at-canopytax>

```bash
cat ~/yarnrc.yml     # or ~/.yarnrc.yml
```

Must contain:

```yaml
npmScopes:
  canopytax:
    npmRegistryServer: "https://npm.pkg.github.com"
    npmAuthToken: "YOUR_AUTH_TOKEN"
```

---

## Step 0 — no tooling

```bash
open index.html        # or just double-click it
# it works. no build step exists.
```

## Step 1 — modules, then break it

```bash
mkdir src
# split into src/menu.js, src/money.js, src/app.js using import/export
# index.html: <script type="module" src="src/app.js"></script>
# reload — still works

# now use lodash (already installed):
#   import { sumBy } from "lodash";
# reload — BREAKS:
#   Failed to resolve module specifier "lodash"
```

## Step 2 — webpack

```bash
# already installed:  yarn add -D webpack webpack-cli
# write webpack.config.js  (entry / output / devtool)
yarn build
# index.html: <script src="build/app.js"></script>
# reload — works

ls -la build/          # look at what you got
```

## Step 3 — babel

```bash
# react already installed
mv src/app.js src/app.jsx      # write JSX, update entry, add <div id="root">
yarn build                     # FAILS: Module parse failed: Unexpected token

# already installed:
#   yarn add -D @babel/core @babel/preset-env @babel/preset-react \
#               @babel/preset-typescript babel-loader
# write babel.config.js
# add resolve.extensions + module.rules[babel-loader] to webpack.config.js
yarn build                     # works

npx babel src/app.jsx          # see JSX become _jsx() calls
mv src/menu.js src/menu.ts     # add types
yarn build                     # still works — you never configured TypeScript
```

## Step 4 — typescript

```bash
# introduce a type error on purpose
yarn build             # STILL PASSES — babel never read the types

# already installed:
#   yarn add -D typescript @types/react @types/react-dom @types/lodash
# write tsconfig.json  (noEmit: true)
yarn types             # caught
```

## Step 5 — eslint

```bash
# plant: duplicate import, unused var, console.log, `== NaN`
yarn build && yarn types    # both pass

# already installed:
#   yarn add -D eslint @eslint/js typescript-eslint globals
# write eslint.config.mjs
yarn lint              # all of it, reported
yarn lint --fix        # some of it, fixed
```

## Step 6 — prettier

```bash
# mangle a file's formatting on purpose
yarn format
git diff               # everything snaps to one style
```

## Step 7 — the Canopy reveal

```bash
yarn add -D canopy-webpack-config babel-preset-canopy eslint-config-canopy \
            @babel/runtime @babel/plugin-transform-runtime babel-loader
```

401 or 404? Your `@canopytax` scope isn't set up — see Setup above.

```js
// webpack.config.js
const canopyWebpackConfig = require("canopy-webpack-config");
module.exports = canopyWebpackConfig("orders-ui", {}, { typescript: true });

// babel.config.js
module.exports = { presets: ["babel-preset-canopy"] };

// eslint.config.mjs
import canopyConfig from "eslint-config-canopy";
export default [...canopyConfig];
```

Then prove it isn't magic — dump the fully merged config:

```bash
yarn analyze-dev
```

---

## All scripts

```json
"scripts": {
  "build":        "webpack --mode production",
  "dev":          "webpack --mode development --watch",
  "types":        "tsc --noEmit",
  "lint":         "eslint .",
  "format":       "prettier --write .",
  "format:check": "prettier --check .",
  "analyze-dev":  "webpack --config webpack.config.js --env debug=true"
}
```

## Fell behind?

```bash
git checkout solution      # the finished repo
git checkout master        # back to your work
```
