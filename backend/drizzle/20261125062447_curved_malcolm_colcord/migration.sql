ALTER TABLE "users" RENAME COLUMN "password" TO "pin";--> statement-breakpoint
ALTER TABLE "users" ALTER COLUMN "pin" SET DATA TYPE varchar(6) USING "pin"::varchar(6);