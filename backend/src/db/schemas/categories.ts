import { integer, pgTable , serial , varchar } from "drizzle-orm/pg-core";
import { users } from "./users.js";

export const categories = pgTable('categories',{
    id: serial().primaryKey(),
    name: varchar({length : 50}).notNull(),
    user_id : integer().notNull().references(()=> users.id)
})

export type Categories = typeof categories.$inferSelect
export type NewCategories = typeof categories.$inferInsert