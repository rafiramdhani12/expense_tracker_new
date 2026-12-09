import { integer, pgTable , serial , varchar , text, timestamp} from "drizzle-orm/pg-core";
import { users } from "./users.js";
import { categories } from "./categories.js";
import { wallets } from "./wallets.js";

export const expenses = pgTable("expenses",{
    id: serial().primaryKey(),
    title: varchar({length: 75}).notNull(),
    subtitle: varchar({length: 75}).notNull(),
    nominal: integer().notNull().default(0),
    image: text().array().notNull().default([]),
    date: timestamp().notNull().defaultNow(),
    user_id: integer().notNull().references(() => users.id,{onDelete : 'cascade'}),
    category_id: integer().notNull().references(()=>categories.id,{onDelete : 'cascade'}),
    wallet_id: integer().notNull().references(()=> wallets.id,{onDelete: 'cascade'})
})

export type Expenses = typeof expenses.$inferSelect
export type NewExpenses = typeof expenses.$inferInsert