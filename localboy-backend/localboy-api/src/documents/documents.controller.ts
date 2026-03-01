import {
    Controller,
    Get,
    Post,
    UseGuards,
    Request,
    UseInterceptors,
    UploadedFile,
    Body,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { FileInterceptor } from '@nestjs/platform-express';
import { Request as ExpressRequest } from 'express';
import { DocumentsService } from './documents.service';

@Controller('documents')
export class DocumentsController {
    constructor(private documentsService: DocumentsService) { }

    @Post('upload')
    @UseGuards(AuthGuard('jwt'))
    @UseInterceptors(
        FileInterceptor('file', {
            limits: { fileSize: 5 * 1024 * 1024 }, // 5 MB
        }),
    )
    async uploadDocument(
        @Request() req: ExpressRequest & { user?: { id: string } },
        @UploadedFile() file: Express.Multer.File,
        @Body('doc_type') docType: string,
    ): Promise<any> {
        const userId = req.user?.id;
        if (!userId) {
            throw new Error('User ID is required');
        }
        if (!file) {
            throw new Error('File is required');
        }
        return this.documentsService.uploadDocument(userId, docType, file);
    }

    @Get('my-documents')
    @UseGuards(AuthGuard('jwt'))
    async getMyDocuments(
        @Request() req: ExpressRequest & { user?: { id: string } },
    ): Promise<any> {
        const userId = req.user?.id;
        if (!userId) {
            throw new Error('User ID is required');
        }
        return this.documentsService.getMyDocuments(userId);
    }

    @Get('status')
    @UseGuards(AuthGuard('jwt'))
    async getDocumentStatus(
        @Request() req: ExpressRequest & { user?: { id: string } },
    ): Promise<any> {
        const userId = req.user?.id;
        if (!userId) {
            throw new Error('User ID is required');
        }
        return this.documentsService.getDocumentStatus(userId);
    }
}
