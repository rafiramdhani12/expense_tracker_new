import {pgTable , serial , varchar} from 'drizzle-orm/pg-core'

export const users = pgTable("users",{
    id: serial().primaryKey(),
    username: varchar({length : 50}).notNull(),
    pin: varchar({length: 6}).notNull()
})

export type Users = typeof users.$inferSelect;
export type NewUsers = typeof users.$inferInsert;