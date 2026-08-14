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
