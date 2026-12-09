import { Injectable, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { InjectDrizzle } from '@nestjs/drizzle';
import { eq } from 'drizzle-orm';
import { NodePgDatabase } from 'drizzle-orm/node-postgres';
import { expenses } from '../db/schemas/expenses.js';
import { users, type NewUsers } from '../db/schemas/users.js';

@Injectable()
export class UsersService {
  constructor(
    @InjectDrizzle()
    private readonly db: NodePgDatabase,
  ) {}

  async create(data: NewUsers) {
    const [created] = await this.db
      .insert(users)
      .values(data)
      .returning({
        id: users.id,
        username: users.username,
        pin: users.pin
      });

    return created;
  }

  async login(data: NewUsers) {
    const [user] = await this.db
      .select()
      .from(users)
      .where(eq(users.username, data.username));

    
    if (!user || user.pin !== data.pin) {
      throw new UnauthorizedException('Username atau password salah');
    }

    return {
      message: 'Login berhasil',
      user: {
        id: user.id,
        username: user.username,
      },
    };
  }

  findAll() {
    return this.db
      .select({
        id: users.id,
        username: users.username,
        expenses: expenses,
      })
      .from(users)
      .leftJoin(expenses, eq(users.id, expenses.user_id));
  }

  async findOne(id: number) {
    const [user] = await this.db
      .select({
        id: users.id,
        username: users.username,
      })
      .from(users)
      .where(eq(users.id, id));

    if (!user) {
      throw new NotFoundException(`User dengan ID ${id} tidak ditemukan`);
    }

    return user;
  }

  async update(id: number, data: Partial<NewUsers>) {
    const [updated] = await this.db
      .update(users)
      .set(data)
      .where(eq(users.id, id))
      .returning({
        id: users.id,
        username: users.username,
      });

    if (!updated) {
      throw new NotFoundException(`User dengan ID ${id} tidak ditemukan`);
    }

    return updated;
  }

  async remove(id: number) {
    const [deleted] = await this.db
      .delete(users)
      .where(eq(users.id, id))
      .returning({
        id: users.id,
        username: users.username,
      });

    if (!deleted) {
      throw new NotFoundException(`User dengan ID ${id} tidak ditemukan`);
    }

    return deleted;
  }
}