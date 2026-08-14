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
