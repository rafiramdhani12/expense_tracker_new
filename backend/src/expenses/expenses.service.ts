import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { expenses, NewExpenses } from '../db/schemas/expenses.js';
import { InjectDrizzle } from '@nestjs/drizzle';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import { and, eq, gte, sum } from 'drizzle-orm';

@Injectable()
export class ExpensesService {

  constructor(
    @InjectDrizzle()
    private readonly db : NodePgDatabase
  ){}

  async create(data : NewExpenses) {
    const [created] = await this.db.insert(expenses)
    .values(data).returning({
      id : expenses.id,
      title : expenses.title,
      subtitle : expenses.subtitle,
      nominal : expenses.nominal,
      image : expenses.image,
      date: expenses.date,
      user_id : expenses.user_id,
      category_id : expenses.category_id,
      wallet_id : expenses.wallet_id
    })

    return created
  }

  findAll(userId?: number) {
  if (userId) {
    return this.db
      .select()
      .from(expenses)
      .where(eq(expenses.user_id, userId));
  }

  return this.db.select().from(expenses);
  }
  
  findOne(id: number) {
    return `This action returns a #${id} expense`;
  }

  async update(id: number, data: Partial<NewExpenses>) {
    const [updated] = await this.db
      .update(expenses)
      .set(data)
      .where(eq(expenses.id, id))
      .returning();

    if (!updated) {
      throw new NotFoundException(`Expense dengan ID ${id} tidak ditemukan`);
    }

    return updated;
  }

 async remove(id: number) {
  const [deleted] = await this.db
    .delete(expenses)
    .where(eq(expenses.id, id))
    .returning();

  if (!deleted) {
    throw new NotFoundException(`Expense dengan ID ${id} tidak ditemukan`);
  }

  return deleted;
  }

  async sum(userId: number, period?: 'day' | 'week' | 'month') {
    // Filter wajib: hanya hitung pengeluaran milik userId tertentu
    const conditions = [eq(expenses.user_id, userId)];

    // Jika parameter period dikirim, tambahkan filter tanggal >= startDate
    if (period) {
      const startDate = this.getStartDate(period);
      conditions.push(gte(expenses.date, startDate));
    }

    const [result] = await this.db
      .select({
        total: sum(expenses.nominal),
      })
      .from(expenses)
      .where(and(...conditions));

    return {
      user_id: userId,
      period: period ?? 'all',
      total_expense: Number(result?.total ?? 0),
    };
  }

  private getStartDate(period: 'day' | 'week' | 'month'): Date {
    const now = new Date();

    if (period === 'day') {
      // Mulai hari ini jam 00:00:00
      now.setHours(0, 0, 0, 0);
      return now;
    }

    if (period === 'week') {
      // Mulai hari Senin minggu ini jam 00:00:00
      const day = now.getDay(); // 0 = Minggu, 1 = Senin, ..., 6 = Sabtu
      const diffToMonday = day === 0 ? 6 : day - 1;
      now.setDate(now.getDate() - diffToMonday);
      now.setHours(0, 0, 0, 0);
      return now;
    }

    if (period === 'month') {
      // Mulai tanggal 1 bulan ini jam 00:00:00
      return new Date(now.getFullYear(), now.getMonth(), 1, 0, 0, 0, 0);
    }

    throw new BadRequestException('Filter period hanya boleh: day, week, atau month');
  }
}
