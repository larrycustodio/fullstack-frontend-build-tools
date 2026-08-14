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
