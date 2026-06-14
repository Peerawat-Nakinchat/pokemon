export interface PokemonEntity {
  id: number;
  name: string;
  types: string[];
  imageUrl: string;
  weight?: number;
  height?: number;
  stats?: {
    hp: number;
    attack: number;
    defense: number;
    speed: number;
  };
}