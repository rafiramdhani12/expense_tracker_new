import { integer, pgTable , serial , varchar} from "drizzle-orm/pg-core";
import { users } from "./users.js";

export const wallets = pgTable("wallets",{
    id: serial().primaryKey(),
    name:varchar({length: 15}).notNull(),
    user_id: integer().notNull().references(()=>users.id)
})

export type Wallets = typeof wallets.$inferSelect
export type NewWallets = typeof wallets.$inferInsert