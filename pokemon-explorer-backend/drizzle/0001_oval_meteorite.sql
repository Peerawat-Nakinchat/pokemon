ALTER TABLE "battle_events" ADD COLUMN "description" varchar(255) NOT NULL;--> statement-breakpoint
ALTER TABLE "battle_events" ADD COLUMN "damage_dealt" integer;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "player_pokemon_id" integer NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "opponent_pokemon_id" integer NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "status" varchar(20) DEFAULT 'ONGOING' NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "current_turn" integer DEFAULT 1 NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "player_hp" integer NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "opponent_hp" integer NOT NULL;--> statement-breakpoint
ALTER TABLE "battle_events" DROP COLUMN "attacker_id";--> statement-breakpoint
ALTER TABLE "battle_events" DROP COLUMN "defender_id";--> statement-breakpoint
ALTER TABLE "battle_events" DROP COLUMN "action_type";--> statement-breakpoint
ALTER TABLE "battle_events" DROP COLUMN "damage";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "pokemon_1_id";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "pokemon_2_id";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "winner_pokemon_id";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "battle_result";