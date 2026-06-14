ALTER TABLE "battles" ADD COLUMN "player_team" jsonb NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "enemy_team" jsonb NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" ADD COLUMN "updated_at" timestamp with time zone DEFAULT now() NOT NULL;--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "player_pokemon_id";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "opponent_pokemon_id";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "current_turn";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "player_hp";--> statement-breakpoint
ALTER TABLE "battles" DROP COLUMN "opponent_hp";