import { Injectable, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { DriverDocument } from '../entities/document.entity';
import * as path from 'path';
import * as fs from 'fs';

const REQUIRED_DOCS = ['aadhaar', 'dl', 'rc', 'insurance'];

@Injectable()
export class DocumentsService {
    constructor(
        @InjectRepository(DriverDocument)
        private documentsRepository: Repository<DriverDocument>,
    ) { }

    async uploadDocument(
        userId: string,
        docType: string,
        file: Express.Multer.File,
    ) {
        if (!REQUIRED_DOCS.includes(docType)) {
            throw new BadRequestException(
                `Invalid document type. Must be one of: ${REQUIRED_DOCS.join(', ')}`,
            );
        }

        // Create uploads directory if not exists
        const uploadsDir = path.join(process.cwd(), 'uploads', 'documents', userId);
        if (!fs.existsSync(uploadsDir)) {
            fs.mkdirSync(uploadsDir, { recursive: true });
        }

        // Save file
        const fileName = `${docType}_${Date.now()}${path.extname(file.originalname)}`;
        const filePath = path.join(uploadsDir, fileName);
        fs.writeFileSync(filePath, file.buffer);

        // Store relative path
        const relativePath = `uploads/documents/${userId}/${fileName}`;

        // Check for existing document of same type (replace it)
        const existing = await this.documentsRepository.findOne({
            where: { user_id: userId, doc_type: docType },
        });

        if (existing) {
            // Delete old file if it exists
            const oldPath = path.join(process.cwd(), existing.file_path);
            if (fs.existsSync(oldPath)) {
                fs.unlinkSync(oldPath);
            }

            existing.file_path = relativePath;
            existing.original_name = file.originalname;
            existing.status = 'pending';
            return this.documentsRepository.save(existing);
        }

        const document = this.documentsRepository.create({
            user_id: userId,
            doc_type: docType,
            file_path: relativePath,
            original_name: file.originalname,
            status: 'pending',
        });

        return this.documentsRepository.save(document);
    }

    async getMyDocuments(userId: string) {
        const docs = await this.documentsRepository.find({
            where: { user_id: userId },
            order: { uploaded_at: 'DESC' },
        });

        // Return status for each doc type
        const result = REQUIRED_DOCS.map((type) => {
            const doc = docs.find((d) => d.doc_type === type);
            return {
                doc_type: type,
                label: this.getDocLabel(type),
                uploaded: !!doc,
                status: doc?.status || 'not_uploaded',
                file_path: doc?.file_path || null,
                original_name: doc?.original_name || null,
                uploaded_at: doc?.uploaded_at || null,
            };
        });

        return result;
    }

    async getDocumentStatus(userId: string) {
        const docs = await this.documentsRepository.find({
            where: { user_id: userId },
        });

        const uploadedTypes = docs.map((d) => d.doc_type);
        const allUploaded = REQUIRED_DOCS.every((type) =>
            uploadedTypes.includes(type),
        );

        return {
            all_uploaded: allUploaded,
            total_required: REQUIRED_DOCS.length,
            total_uploaded: docs.length,
            missing: REQUIRED_DOCS.filter((type) => !uploadedTypes.includes(type)),
        };
    }

    private getDocLabel(type: string): string {
        switch (type) {
            case 'aadhaar':
                return 'Aadhaar Card';
            case 'dl':
                return 'Driving License';
            case 'rc':
                return 'Vehicle RC';
            case 'insurance':
                return 'Vehicle Insurance';
            default:
                return type;
        }
    }
}
