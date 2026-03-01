import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { MulterModule } from '@nestjs/platform-express';
import { DocumentsService } from './documents.service';
import { DocumentsController } from './documents.controller';
import { DriverDocument } from '../entities/document.entity';

@Module({
    imports: [
        TypeOrmModule.forFeature([DriverDocument]),
        MulterModule.register({
            storage: undefined, // use memory storage for manual file handling
        }),
    ],
    controllers: [DocumentsController],
    providers: [DocumentsService],
    exports: [DocumentsService],
})
export class DocumentsModule { }
