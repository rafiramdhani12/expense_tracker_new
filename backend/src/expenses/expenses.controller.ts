// src/expenses/expenses.controller.ts
import { Controller, Get, Post, Body, Patch, Param, Delete, Put, Query, ParseIntPipe, UseInterceptors, UploadedFiles } from '@nestjs/common';
import { ExpensesService } from './expenses.service.js';
import type { NewExpenses } from '../db/schemas/expenses.js';
import { FilesInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { extname } from 'path';

@Controller('expenses')
export class ExpensesController {
  constructor(private readonly expensesService: ExpensesService) {}

  @Post()
  create(@Body() data: NewExpenses) {
    return this.expensesService.create(data);
  }

  @Post('upload')
  @UseInterceptors(
  FilesInterceptor('images', 5, {
    storage: diskStorage({
      destination: './uploads',
      filename: (req, file, cb) => {
        const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
        cb(null, `${uniqueSuffix}${extname(file.originalname)}`);
      },
    }),
  }),
)
uploadImages(@UploadedFiles() files: Array<Express.Multer.File>) {
  const urls = files.map((file) => `/uploads/${file.filename}`);
  return { urls };
}

  @Get()
  findAll(@Query('user_id') userId?: string) {
  return this.expensesService.findAll(userId ? +userId : undefined);
  }

  @Get('sum/:userId')
  sum(
    @Param('userId', ParseIntPipe) userId: number,
    @Query('period') period?: 'day' | 'week' | 'month',
  ) {
    return this.expensesService.sum(userId, period);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.expensesService.findOne(+id);
  }

  @Put(':id')
  update(@Param('id') id: string, @Body() data: Partial<NewExpenses>) {
    return this.expensesService.update(+id, data);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.expensesService.remove(+id);
  }
}