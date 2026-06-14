// src/infrastructure/database/schema/pokemon.schema.ts
import { pgTable, uuid, integer, varchar, text, timestamp, uniqueIndex, index } from 'drizzle-orm/pg-core';
import { users } from './auth.schema';

export const favorites = pgTable('favorites', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').notNull().references(() => users.id, { onDelete: 'cascade' }),
  pokemonId: integer('pokemon_id').notNull(), // Integer from PokéAPI
  createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
}, (table) => {
  return {
    // ป้องกันการกด Favorite โปเกมอนตัวเดิมซ้ำ
    userPokemonUnique: uniqueIndex('fav_user_pokemon_uidx').on(table.userId, table.pokemonId),
    userIdIdx: index('fav_user_id_idx').on(table.userId),
  };
});

export const collections = pgTable('collections', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').notNull().references(() => users.id, { onDelete: 'cascade' }),
  pokemonId: integer('pokemon_id').notNull(),
  nickname: varchar('nickname', { length: 50 }),
  notes: text('notes'),
  capturedAt: timestamp('captured_at', { withTimezone: true }).defaultNow().notNull(),
  createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
}, (table) => {
  return {
    userIdIdx: index('col_user_id_idx').on(table.userId),
    pokemonIdIdx: index('col_pokemon_id_idx').on(table.pokemonId),
  };
});