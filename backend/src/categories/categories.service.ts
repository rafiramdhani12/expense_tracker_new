import { Injectable } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { eq } from 'drizzle-orm';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import { categories, type NewCategories } from '../db/schemas/categories.js';

@Injectable()
export class CategoriesService {
  constructor(
    @InjectDrizzle()
    private readonly db: NodePgDatabase,
  ) {}

  async create(data: NewCategories) {
    const [created] = await this.db
      .insert(categories)
      .values(data)
      .returning({
        id: categories.id,
        name: categories.name,
        user_id: categories.user_id,
      });
    return created;
  }

  findAll() {
    return this.db.select().from(categories);
  }

  async findByUser(userId: number) {
    return await this.db
      .select()
      .from(categories)
      .where(eq(categories.user_id, userId));
  }

  async findOne(id: number) {
    const [category] = await this.db
      .select()
      .from(categories)
      .where(eq(categories.id, id));
    return category;
  }

  async update(id: number, data: Partial<NewCategories>) {
    const [updated] = await this.db
      .update(categories)
      .set(data)
      .where(eq(categories.id, id))
      .returning();
    return updated;
  }

  async remove(id: number) {
    const [deleted] = await this.db
      .delete(categories)
      .where(eq(categories.id, id))
      .returning();
    return deleted;
  }
}