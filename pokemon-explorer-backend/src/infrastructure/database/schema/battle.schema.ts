// src/infrastructure/database/schema/battle.schema.ts
import { pgTable, uuid, integer, varchar, timestamp, index, jsonb } from 'drizzle-orm/pg-core';
import { relations } from 'drizzle-orm';
import { users } from './auth.schema';

export const battles = pgTable('battles', {
  id: uuid('id').defaultRandom().primaryKey(),
  userId: uuid('user_id').notNull().references(() => users.id, { onDelete: 'cascade' }),
  
  // เปลี่ยนมาใช้ jsonb เพื่อรองรับรหัสโปเกมอน 3 ตัว เช่น [16, 3, 38]
  playerTeam: jsonb('player_team').notNull(),
  enemyTeam: jsonb('enemy_team').notNull(),
  
  // สถานะปรับให้ครอบคลุม: ONGOING, WON, LOST, DRAW
  status: varchar('status', { length: 20 }).notNull().default('ONGOING'), 
  
  createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp('updated_at', { withTimezone: true }).defaultNow().notNull(), // เพิ่ม updatedAt ไว้ track การจบแมตช์
}, (table) => {
  return {
    userIdIdx: index('bat_user_id_idx').on(table.userId),
  };
});

export const battleEvents = pgTable('battle_events', {
  id: uuid('id').defaultRandom().primaryKey(),
  battleId: uuid('battle_id').notNull().references(() => battles.id, { onDelete: 'cascade' }),
  turnNumber: integer('turn_number').notNull(),
  
  // เก็บ Log การโจมตี เช่น "Venusaur ใช้ Solar Beam ใส่ Charizard!"
  description: varchar('description', { length: 255 }).notNull(),
  damageDealt: integer('damage_dealt'),
  
  createdAt: timestamp('created_at', { withTimezone: true }).defaultNow().notNull(),
}, (table) => {
  return {
    battleIdIdx: index('be_battle_id_idx').on(table.battleId),
  };
});

export const battlesRelations = relations(battles, ({ many }) => ({
  events: many(battleEvents),
}));