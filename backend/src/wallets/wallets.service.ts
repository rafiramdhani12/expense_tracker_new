import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { eq } from 'drizzle-orm';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import { type NewWallets, wallets } from '../db/schemas/wallets.js';

@Injectable()
export class WalletsService {
  constructor(
    @InjectDrizzle()
    private readonly db: NodePgDatabase,
  ) {}

  async create(data: NewWallets) {
    const [created] = await this.db
      .insert(wallets)
      .values(data)
      .returning({
        id: wallets.id,
        name: wallets.name,
        user_id: wallets.user_id,
      });
    return created;
  }

  findAll() {
    return this.db.select().from(wallets);
  }

  async findByUser(userId: number) {
    return await this.db
      .select()
      .from(wallets)
      .where(eq(wallets.user_id, userId));
  }

  async findOne(id: number) {
    const [wallet] = await this.db
      .select()
      .from(wallets)
      .where(eq(wallets.id, id));
    return wallet;
  }

  async update(id: number, data: Partial<NewWallets>) {
    const [updated] = await this.db
      .update(wallets)
      .set(data)
      .where(eq(wallets.id, id))
      .returning();
    return updated;
  }

  async remove(id: number) {
    const [deleted] = await this.db
      .delete(wallets)
      .where(eq(wallets.id, id))
      .returning();
    return deleted;
  }
}